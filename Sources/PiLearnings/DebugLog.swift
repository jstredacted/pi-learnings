import Foundation

enum DebugLog {
    private static var logURL: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent(".pi/agent/state/pi-learnings/debug.log")
    }

    static func write(_ message: String) {
        let line = "[\(ISO8601DateFormatter().string(from: Date()))] \(message)\n"
        do {
            try FileManager.default.createDirectory(at: logURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: logURL.path), let handle = try? FileHandle(forWritingTo: logURL) {
                try handle.seekToEnd()
                try handle.write(contentsOf: Data(line.utf8))
                try handle.close()
            } else {
                try line.write(to: logURL, atomically: true, encoding: .utf8)
            }
        } catch {
            NSLog("PiLearnings debug log failed: \(error.localizedDescription)")
        }
    }
}
