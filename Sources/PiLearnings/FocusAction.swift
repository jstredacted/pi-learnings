import AppKit
import Foundation

struct LearningRoute: Equatable, Sendable {
    let runId: String
    let candidateId: String?
    let summaryPath: String?
    let sessionFile: String?
    let openCommand: String?

    init(learning: LearningSnapshot) {
        runId = learning.id
        candidateId = learning.candidateId
        summaryPath = learning.summaryPath
        sessionFile = learning.sessionFile
        openCommand = learning.openCommand
    }

    init(runId: String, candidateId: String? = nil, summaryPath: String? = nil, sessionFile: String? = nil, openCommand: String? = nil) {
        self.runId = runId
        self.candidateId = candidateId
        self.summaryPath = summaryPath
        self.sessionFile = sessionFile
        self.openCommand = openCommand
    }

    init?(userInfo: [AnyHashable: Any]) {
        guard let runId = userInfo["runId"] as? String else { return nil }
        self.runId = runId
        self.candidateId = userInfo["candidateId"] as? String
        self.summaryPath = userInfo["summaryPath"] as? String
        self.sessionFile = userInfo["sessionFile"] as? String
        self.openCommand = userInfo["openCommand"] as? String
    }

    var userInfo: [String: String] {
        var values = ["runId": runId]
        if let candidateId { values["candidateId"] = candidateId }
        if let summaryPath { values["summaryPath"] = summaryPath }
        if let sessionFile { values["sessionFile"] = sessionFile }
        if let openCommand { values["openCommand"] = openCommand }
        return values
    }
}

enum FocusAction {
    static func focus(_ learning: LearningSnapshot?) {
        guard let learning else {
            DebugLog.write("focus skipped: missing learning")
            return
        }
        focus(LearningRoute(learning: learning))
    }

    static func openLatestDgmRun() {
        openSummary(path: NSHomeDirectory() + "/.pi/agent/state/pi-learnings/dgm/latest-summary.json", runId: "latest-dgm")
    }

    static func openLatestReplaySummary() {
        openSummary(path: NSHomeDirectory() + "/.pi/agent/state/pi-learnings/dgm/replay-summary.json", runId: "latest-replay")
    }

    static func openLatestMutationLedger() {
        openSummary(path: NSHomeDirectory() + "/.pi/agent/state/pi-learnings/mutations.jsonl", runId: "latest-mutation")
    }

    static func openLatestBranchStatus() {
        openGhostty(command: "cd ~/.pi/agent/self-learning/dgm && bun branch-manager.ts list | less")
    }

    private static func openSummary(path: String, runId: String) {
        focus(LearningRoute(runId: runId, summaryPath: path))
    }

    static func openLatestLearning() {
        let runsDir = URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent(".pi/agent/state/pi-learnings/runs", isDirectory: true)

        do {
            let runs = try FileManager.default.contentsOfDirectory(
                at: runsDir,
                includingPropertiesForKeys: [.contentModificationDateKey, .isDirectoryKey]
            )
            .filter { url in
                (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
            }
            .sorted { lhs, rhs in
                let lhsDate = (try? lhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                let rhsDate = (try? rhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                return lhsDate > rhsDate
            }

            guard let latest = runs.first else {
                DebugLog.write("open latest learning skipped: no run directories")
                return
            }

            let summary = latest.appendingPathComponent("summary.md")
            let route = LearningRoute(
                runId: latest.lastPathComponent,
                summaryPath: FileManager.default.fileExists(atPath: summary.path) ? summary.path : latest.path
            )
            focus(route)
        } catch {
            DebugLog.write("open latest learning failed: \(error.localizedDescription)")
        }
    }

    static func focus(_ route: LearningRoute) {
        DebugLog.write("focus route runId=\(route.runId) candidateId=\(route.candidateId ?? "none")")

        if let command = route.openCommand, !command.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            runShell(command)
            return
        }

        if let sessionFile = route.sessionFile, !sessionFile.isEmpty {
            openGhostty(command: "pi --session \(shellQuote(sessionFile))")
            return
        }

        if let summaryPath = route.summaryPath, !summaryPath.isEmpty {
            let dir = (summaryPath as NSString).deletingLastPathComponent
            openGhostty(command: "cd \(shellQuote(dir)) && less \(shellQuote(summaryPath))")
            return
        }

        activateGhosttyApp()
    }

    private static func openGhostty(command: String) {
        let script = "open -na Ghostty --args -e /bin/zsh -lc \(shellQuote(command))"
        runShell(script)
    }

    private static func activateGhosttyApp() {
        let script = "tell application id \"com.mitchellh.ghostty\" to activate"
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        do {
            try process.run()
            process.waitUntilExit()
            DebugLog.write("activated Ghostty via AppleScript status=\(process.terminationStatus)")
        } catch {
            DebugLog.write("failed to activate Ghostty via AppleScript: \(error.localizedDescription)")
            runShell("open -b com.mitchellh.ghostty")
        }
    }

    private static func runShell(_ command: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-lc", command]
        var env = ProcessInfo.processInfo.environment
        env["PATH"] = [
            "/opt/homebrew/bin",
            "/usr/local/bin",
            "\(NSHomeDirectory())/.bun/bin",
            "\(NSHomeDirectory())/.local/bin",
            "/usr/bin",
            "/bin",
            "/usr/sbin",
            "/sbin",
            env["PATH"] ?? "",
        ].joined(separator: ":")
        process.environment = env
        do {
            try process.run()
            DebugLog.write("ran route shell command")
        } catch {
            DebugLog.write("route shell command failed: \(error.localizedDescription)")
        }
    }

    private static func shellQuote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }
}
