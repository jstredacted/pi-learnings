import Darwin
import Foundation

struct CycleScheduleStatus: Equatable {
    let isLoaded: Bool
    let isRunning: Bool
    let intervalSeconds: Int?
    let lastScheduledRunPath: String?
    let lastScheduledRunAt: Date?
    let nextRunAt: Date?
    let remainingSeconds: Int?
    let displayText: String
    let statusText: String
    let nextRunText: String
    let lastRunText: String
    let intervalText: String
    let detailText: String

    static let unknown = CycleScheduleStatus(
        isLoaded: false,
        isRunning: false,
        intervalSeconds: nil,
        lastScheduledRunPath: nil,
        lastScheduledRunAt: nil,
        nextRunAt: nil,
        remainingSeconds: nil,
        displayText: "--",
        statusText: "Cycle: unknown",
        nextRunText: "Next: unknown",
        lastRunText: "Last scheduled: unknown",
        intervalText: "Interval: unknown",
        detailText: "Schedule state unavailable"
    )
}

final class CycleScheduleMonitor {
    private let label = "com.justin.pi-learnings.cycle"
    private let stdoutPath = NSHomeDirectory() + "/.pi/agent/state/pi-learnings/logs/cycle-stdout.log"
    private let fallbackIntervalSeconds = 14_400

    func refresh() -> CycleScheduleStatus {
        let launchctl = runLaunchctlPrint()
        let launchText = launchctl.output
        let isLoaded = launchctl.status == 0 && !launchText.localizedCaseInsensitiveContains("Could not find service")
        let isRunning = parseIsRunning(launchText)
        let interval = parseInterval(launchText) ?? fallbackIntervalSeconds
        let last = parseLastScheduledRun()
        let next = last.date.map { $0.addingTimeInterval(TimeInterval(interval)) }
        let remaining = next.map { Int($0.timeIntervalSinceNow.rounded(.up)) }

        let display: String
        if isRunning {
            display = "RUN"
        } else if let remaining {
            display = formatRemaining(remaining)
        } else {
            display = "--"
        }

        let statusText = isRunning ? "Cycle: running" : isLoaded ? "Cycle: waiting" : "Cycle: not loaded"
        let nextText = next.map { date in
            if isRunning { return "Next: running now" }
            if let remaining { return "Next: \(formatDate(date)) (\(formatRemaining(remaining)))" }
            return "Next: \(formatDate(date))"
        } ?? "Next: unknown"
        let lastText = last.date.map { "Last scheduled: \(formatDate($0))" } ?? "Last scheduled: unknown"
        let intervalText = "Interval: \(formatInterval(interval))"
        let detail = [statusText, nextText, lastText, intervalText].joined(separator: " · ")

        return CycleScheduleStatus(
            isLoaded: isLoaded,
            isRunning: isRunning,
            intervalSeconds: interval,
            lastScheduledRunPath: last.path,
            lastScheduledRunAt: last.date,
            nextRunAt: next,
            remainingSeconds: remaining,
            displayText: display,
            statusText: statusText,
            nextRunText: nextText,
            lastRunText: lastText,
            intervalText: intervalText,
            detailText: detail
        )
    }

    private func runLaunchctlPrint() -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        process.arguments = ["print", "gui/\(getuid())/\(label)"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        do {
            try process.run()
            process.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            return (process.terminationStatus, String(data: data, encoding: .utf8) ?? "")
        } catch {
            return (1, error.localizedDescription)
        }
    }

    private func parseIsRunning(_ text: String) -> Bool {
        // Only trust the top-level LaunchAgent state. `launchctl print` also
        // includes resource/jetsam coalition blocks with `state = active` and
        // `active count = 1` even when the job itself is `state = not running`.
        for rawLine in text.split(separator: "\n") {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("state = ") {
                return line == "state = running"
            }
        }
        return false
    }

    private func parseInterval(_ text: String) -> Int? {
        guard let range = text.range(of: #"run interval = ([0-9]+) seconds"#, options: .regularExpression) else {
            return nil
        }
        let line = String(text[range])
        return Int(line.replacingOccurrences(of: #"[^0-9]"#, with: "", options: .regularExpression))
    }

    private func parseLastScheduledRun() -> (path: String?, date: Date?) {
        guard let text = try? String(contentsOfFile: stdoutPath, encoding: .utf8) else {
            return (nil, nil)
        }
        let lines = text.split(separator: "\n").map(String.init).reversed()
        guard let path = lines.first(where: { $0.contains("/runs/learn-") && $0.hasSuffix("/summary.md") }) else {
            return (nil, nil)
        }
        guard let runIdRange = path.range(of: #"learn-[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}-[0-9]{2}-[0-9]{2}-[0-9]{3}Z"#, options: .regularExpression) else {
            return (path, nil)
        }
        let runId = String(path[runIdRange])
        return (path, parseRunDate(runId))
    }

    private func parseRunDate(_ runId: String) -> Date? {
        let raw = runId.replacingOccurrences(of: "learn-", with: "")
        let parts = raw.split(separator: "T")
        guard parts.count == 2 else { return nil }
        let datePart = String(parts[0])
        let timePart = String(parts[1]).replacingOccurrences(of: "Z", with: "")
        let timePieces = timePart.split(separator: "-")
        guard timePieces.count == 4 else { return nil }
        let iso = "\(datePart)T\(timePieces[0]):\(timePieces[1]):\(timePieces[2]).\(timePieces[3])Z"
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: iso)
    }

    private func formatRemaining(_ seconds: Int) -> String {
        if seconds <= 0 { return "due" }
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let seconds = seconds % 60
        if hours > 0 { return String(format: "%dh%02dm%02ds", hours, minutes, seconds) }
        if minutes > 0 { return String(format: "%dm%02ds", minutes, seconds) }
        return String(format: "%ds", seconds)
    }

    private func formatInterval(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 && minutes > 0 { return "\(hours)h \(minutes)m" }
        if hours > 0 { return "\(hours)h" }
        return "\(minutes)m"
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
