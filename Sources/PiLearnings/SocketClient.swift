import Foundation
import Darwin

final class LearningSocketServer: @unchecked Sendable {
    private let path: String
    private let queue = DispatchQueue(label: "PiLearnings.SocketServer")
    private let decoder = JSONDecoder()
    private var serverFD: Int32 = -1
    private var isRunning = false
    private let onEvent: @MainActor (LearningEvent) -> Void

    init(path: String, onEvent: @escaping @MainActor (LearningEvent) -> Void) {
        self.path = path
        self.onEvent = onEvent
    }

    func start() {
        queue.async { [weak self] in
            self?.startServer()
        }
    }

    func stop() {
        queue.async { [weak self] in
            self?.stopServer()
        }
    }

    private func startServer() {
        guard !isRunning else { return }
        unlink(path)

        let fd = socket(AF_UNIX, SOCK_STREAM, 0)
        guard fd >= 0 else {
            DebugLog.write("socket server failed to create socket")
            return
        }

        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        let utf8 = path.utf8CString
        let maxLength = MemoryLayout.size(ofValue: address.sun_path)
        guard utf8.count <= maxLength else {
            Darwin.close(fd)
            DebugLog.write("socket path too long: \(path)")
            return
        }

        withUnsafeMutableBytes(of: &address.sun_path) { rawBuffer in
            let buffer = rawBuffer.bindMemory(to: CChar.self)
            buffer.initialize(repeating: 0)
            for (index, byte) in utf8.enumerated() where index < buffer.count {
                buffer[index] = byte
            }
        }

        let length = socklen_t(MemoryLayout<sa_family_t>.size + utf8.count)
        let bindResult = withUnsafePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { socketAddress in
                Darwin.bind(fd, socketAddress, length)
            }
        }

        guard bindResult == 0 else {
            let errnoValue = errno
            Darwin.close(fd)
            DebugLog.write("socket bind failed errno=\(errnoValue) path=\(path)")
            return
        }

        chmod(path, 0o600)

        guard listen(fd, 8) == 0 else {
            let errnoValue = errno
            Darwin.close(fd)
            DebugLog.write("socket listen failed errno=\(errnoValue)")
            return
        }

        serverFD = fd
        isRunning = true
        DebugLog.write("listening on \(path)")
        acceptLoop()
    }

    private func acceptLoop() {
        queue.async { [weak self] in
            guard let self, self.isRunning else { return }
            let clientFD = accept(self.serverFD, nil, nil)
            if clientFD >= 0 {
                self.handleClient(fd: clientFD)
            } else if self.isRunning {
                DebugLog.write("socket accept failed errno=\(errno)")
            }
            self.acceptLoop()
        }
    }

    private func handleClient(fd: Int32) {
        queue.async { [weak self] in
            guard let self else {
                Darwin.close(fd)
                return
            }

            var data = Data()
            var buffer = [UInt8](repeating: 0, count: 4096)
            while true {
                let count = Darwin.read(fd, &buffer, buffer.count)
                if count > 0 {
                    data.append(buffer, count: count)
                } else {
                    break
                }
            }
            Darwin.close(fd)
            self.process(data)
        }
    }

    private func process(_ data: Data) {
        guard !data.isEmpty else { return }
        let lines = String(decoding: data, as: UTF8.self).split(separator: "\n", omittingEmptySubsequences: true)
        for line in lines {
            guard let lineData = String(line).data(using: .utf8) else { continue }
            do {
                let event = try decoder.decode(LearningEvent.self, from: lineData)
                DebugLog.write("received event kind=\(event.kind.rawValue) runId=\(event.runId) title=\(event.title)")
                Task { @MainActor in
                    self.onEvent(event)
                }
            } catch {
                DebugLog.write("malformed learning event: \(error.localizedDescription)")
            }
        }
    }

    private func stopServer() {
        guard isRunning else { return }
        isRunning = false
        if serverFD >= 0 {
            Darwin.close(serverFD)
            serverFD = -1
        }
        unlink(path)
        DebugLog.write("socket server stopped")
    }
}
