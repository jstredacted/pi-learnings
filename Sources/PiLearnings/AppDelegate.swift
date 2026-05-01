import AppKit
import Combine
import Foundation

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let store = LearningStore()
    private let soundPlayer = SoundPlayer()
    private let cycleScheduleMonitor = CycleScheduleMonitor()
    private lazy var nativeNotifications = NativeNotificationCenter { route in
        FocusAction.focus(route)
    }
    private var socketServer: LearningSocketServer?
    private var statusItem: NSStatusItem?
    private var menu: NSMenu?
    private var cycleScheduleStatus: CycleScheduleStatus = .unknown
    private var cycleScheduleTimer: Timer?
    private weak var cycleStatusMenuItem: NSMenuItem?
    private weak var nextRunMenuItem: NSMenuItem?
    private weak var lastRunMenuItem: NSMenuItem?
    private weak var intervalMenuItem: NSMenuItem?
    private var cancellables = Set<AnyCancellable>()

    private let socketPath = "/tmp/pi-learnings.sock"

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard enforceSingleInstance() else {
            NSApp.terminate(nil)
            return
        }

        NSApp.setActivationPolicy(.accessory)
        refreshCycleSchedule()
        setupStatusItem()
        setupBindings()
        setupCycleScheduleTimer()
        nativeNotifications.configure()
        AutoLaunchManager.ensureEnabled(executablePath: Bundle.main.executablePath)

        socketServer = LearningSocketServer(path: socketPath) { [weak self] event in
            guard let self else { return }
            self.store.apply(event)
            self.soundPlayer.handle(event)
            self.nativeNotifications.handle(event: event, learning: self.store.learning(id: event.candidateId ?? event.runId))
        }
        socketServer?.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        cycleScheduleTimer?.invalidate()
        socketServer?.stop()
    }

    private func setupBindings() {
        store.$aggregate
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] aggregate in
                self?.updateStatusItemIcon(aggregate: aggregate)
            }
            .store(in: &cancellables)
    }

    private func setupCycleScheduleTimer() {
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.refreshCycleSchedule()
            }
        }
        cycleScheduleTimer = timer
        RunLoop.main.add(timer, forMode: .common)
        RunLoop.main.add(timer, forMode: .eventTracking)
    }

    private func refreshCycleSchedule() {
        cycleScheduleStatus = cycleScheduleMonitor.refresh()
        updateStatusItemIcon(aggregate: store.aggregate)
        updateCycleScheduleMenuItems()
    }

    private func updateCycleScheduleMenuItems() {
        cycleStatusMenuItem?.title = cycleScheduleStatus.statusText
        nextRunMenuItem?.title = cycleScheduleStatus.nextRunText
        lastRunMenuItem?.title = cycleScheduleStatus.lastRunText
        intervalMenuItem?.title = cycleScheduleStatus.intervalText
    }

    private func setupStatusItem() {
        let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        self.statusItem = statusItem
        self.menu = menu
        updateStatusItemIcon(aggregate: store.aggregate)
    }

    private func updateStatusItemIcon(aggregate: LearningAggregate) {
        guard let button = statusItem?.button else { return }
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let image = NSImage(contentsOf: iconURL) {
            image.size = NSSize(width: 18, height: 18)
            button.image = image
        } else {
            button.image = PixelIconRenderer.shared.image(for: aggregate.severity.icon, color: aggregate.severity.color, pixelSize: 1.5)
        }
        button.imagePosition = .imageOnly
        button.title = ""
        if let learning = aggregate.topLearning {
            button.toolTip = "Pi Learnings — \(learning.menuSubtitle) — \(cycleScheduleStatus.detailText)"
        } else {
            button.toolTip = "Pi Learnings — \(cycleScheduleStatus.detailText)"
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let titleItem = NSMenuItem(title: "Pi Learnings", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)
        menu.addItem(NSMenuItem.separator())

        refreshCycleSchedule()

        let cycleStatusItem = NSMenuItem(title: cycleScheduleStatus.statusText, action: nil, keyEquivalent: "")
        cycleStatusItem.isEnabled = false
        cycleStatusMenuItem = cycleStatusItem
        menu.addItem(cycleStatusItem)

        let nextRunItem = NSMenuItem(title: cycleScheduleStatus.nextRunText, action: nil, keyEquivalent: "")
        nextRunItem.isEnabled = false
        nextRunMenuItem = nextRunItem
        menu.addItem(nextRunItem)

        let lastRunItem = NSMenuItem(title: cycleScheduleStatus.lastRunText, action: nil, keyEquivalent: "")
        lastRunItem.isEnabled = false
        lastRunMenuItem = lastRunItem
        menu.addItem(lastRunItem)

        let intervalItem = NSMenuItem(title: cycleScheduleStatus.intervalText, action: nil, keyEquivalent: "")
        intervalItem.isEnabled = false
        intervalMenuItem = intervalItem
        menu.addItem(intervalItem)

        menu.addItem(NSMenuItem.separator())

        let previewItem = NSMenuItem(title: "Preview Notification", action: #selector(previewNotification), keyEquivalent: "")
        previewItem.target = self
        previewItem.isEnabled = true
        menu.addItem(previewItem)

        let latestItem = NSMenuItem(title: "Open Latest Learning", action: #selector(openLatestLearning), keyEquivalent: "")
        latestItem.target = self
        latestItem.isEnabled = true
        menu.addItem(latestItem)

        let latestDgmItem = NSMenuItem(title: "Open Latest DGM Run", action: #selector(openLatestDgmRun), keyEquivalent: "")
        latestDgmItem.target = self
        latestDgmItem.isEnabled = true
        menu.addItem(latestDgmItem)

        let latestReplayItem = NSMenuItem(title: "Open Latest Replay Summary", action: #selector(openLatestReplaySummary), keyEquivalent: "")
        latestReplayItem.target = self
        latestReplayItem.isEnabled = true
        menu.addItem(latestReplayItem)

        let latestMutationItem = NSMenuItem(title: "Open Latest Mutation", action: #selector(openLatestMutation), keyEquivalent: "")
        latestMutationItem.target = self
        latestMutationItem.isEnabled = true
        menu.addItem(latestMutationItem)

        let latestBranchItem = NSMenuItem(title: "Open Branch Status", action: #selector(openLatestBranchStatus), keyEquivalent: "")
        latestBranchItem.target = self
        latestBranchItem.isEnabled = true
        menu.addItem(latestBranchItem)

        let socketItem = NSMenuItem(title: "Socket: \(socketPath)", action: nil, keyEquivalent: "")
        socketItem.isEnabled = false
        menu.addItem(socketItem)

        menu.addItem(NSMenuItem.separator())

        if store.learnings.isEmpty {
            let empty = NSMenuItem(title: "No recent learnings", action: nil, keyEquivalent: "")
            empty.isEnabled = false
            menu.addItem(empty)
        } else {
            for learning in store.learnings.prefix(8) {
                let item = NSMenuItem(title: learning.menuTitle, action: #selector(openLearning(_:)), keyEquivalent: "")
                item.representedObject = learning.id
                item.target = self
                item.isEnabled = true
                menu.addItem(item)

                let detail = NSMenuItem(title: "   \(learning.menuSubtitle)", action: nil, keyEquivalent: "")
                detail.isEnabled = false
                menu.addItem(detail)
            }
        }

        menu.addItem(NSMenuItem.separator())

        let autoLaunchItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        autoLaunchItem.target = self
        autoLaunchItem.state = AutoLaunchManager.isEnabled ? .on : .off
        menu.addItem(autoLaunchItem)

        let revealItem = NSMenuItem(title: "Reveal App in Finder", action: #selector(revealAppInFinder), keyEquivalent: "")
        revealItem.target = self
        menu.addItem(revealItem)

        menu.addItem(NSMenuItem.separator())
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }

    @objc private func previewNotification() {
        nativeNotifications.preview(aggregate: store.aggregate)
    }

    @objc private func openLearning(_ sender: NSMenuItem) {
        guard let id = sender.representedObject as? String else { return }
        FocusAction.focus(store.learning(id: id))
    }

    @objc private func openLatestLearning() {
        FocusAction.openLatestLearning()
    }

    @objc private func openLatestDgmRun() {
        FocusAction.openLatestDgmRun()
    }

    @objc private func openLatestReplaySummary() {
        FocusAction.openLatestReplaySummary()
    }

    @objc private func openLatestMutation() {
        FocusAction.openLatestMutationLedger()
    }

    @objc private func openLatestBranchStatus() {
        FocusAction.openLatestBranchStatus()
    }

    @objc private func toggleLaunchAtLogin() {
        AutoLaunchManager.toggle(executablePath: Bundle.main.executablePath)
    }

    @objc private func revealAppInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    private func enforceSingleInstance() -> Bool {
        let bundleId = Bundle.main.bundleIdentifier ?? "com.justin.pi-learnings"
        let runningApps = NSWorkspace.shared.runningApplications

        let matchingApps = runningApps.filter { app in
            app.bundleIdentifier == bundleId && app.processIdentifier != ProcessInfo.processInfo.processIdentifier
        }

        guard matchingApps.isEmpty else {
            NSLog("PiLearnings: another instance already running (PIDs: \(matchingApps.map { $0.processIdentifier })), terminating this one.")
            return false
        }

        return true
    }
}

enum AutoLaunchManager {
    private static let label = "com.justin.pi-learnings"
    private static let launchAgentsDir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/LaunchAgents", isDirectory: true)
    private static let plistURL = launchAgentsDir.appendingPathComponent("\(label).plist")
    private static let logDir = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent(".pi/agent/state/pi-learnings", isDirectory: true)

    static var isEnabled: Bool {
        FileManager.default.fileExists(atPath: plistURL.path)
    }

    private static var currentExecutablePath: String? {
        guard let plist = NSDictionary(contentsOf: plistURL),
              let args = plist["ProgramArguments"] as? [String] else { return nil }
        return args.first
    }

    static func ensureEnabled(executablePath: String?) {
        guard let executablePath, !executablePath.isEmpty else { return }
        if !isEnabled || currentExecutablePath != executablePath {
            enable(executablePath: executablePath)
            return
        }
        bootstrap()
    }

    static func toggle(executablePath: String?) {
        if isEnabled {
            disable()
        } else {
            enable(executablePath: executablePath)
        }
    }

    static func enable(executablePath: String?) {
        guard let executablePath, !executablePath.isEmpty else { return }

        do {
            try FileManager.default.createDirectory(at: launchAgentsDir, withIntermediateDirectories: true, attributes: nil)
            try FileManager.default.createDirectory(at: logDir, withIntermediateDirectories: true, attributes: nil)
            try plist(executablePath: executablePath).write(to: plistURL, atomically: true, encoding: .utf8)
            bootstrap()
        } catch {
            NSLog("PiLearnings auto-launch enable failed: \(error.localizedDescription)")
        }
    }

    static func disable() {
        bootout()
        try? FileManager.default.removeItem(at: plistURL)
    }

    private static var guiDomain: String {
        "gui/\(getuid())"
    }

    private static func plist(executablePath: String) -> String {
        let stdout = logDir.appendingPathComponent("launchagent-stdout.log").path
        let stderr = logDir.appendingPathComponent("launchagent-stderr.log").path

        return """
        <?xml version=\"1.0\" encoding=\"UTF-8\"?>
        <!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">
        <plist version=\"1.0\">
          <dict>
            <key>Label</key>
            <string>\(label)</string>
            <key>ProgramArguments</key>
            <array>
              <string>\(executablePath)</string>
            </array>
            <key>RunAtLoad</key>
            <true/>
            <key>WorkingDirectory</key>
            <string>\(NSHomeDirectory())</string>
            <key>StandardOutPath</key>
            <string>\(stdout)</string>
            <key>StandardErrorPath</key>
            <string>\(stderr)</string>
            <key>EnvironmentVariables</key>
            <dict>
              <key>HOME</key>
              <string>\(NSHomeDirectory())</string>
              <key>PATH</key>
              <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
            </dict>
          </dict>
        </plist>
        """
    }

    private static func bootout() {
        _ = runLaunchctl(["bootout", guiDomain, plistURL.path])
    }

    private static func bootstrap() {
        guard FileManager.default.fileExists(atPath: plistURL.path) else { return }
        _ = runLaunchctl(["bootstrap", guiDomain, plistURL.path])
    }

    @discardableResult
    private static func runLaunchctl(_ arguments: [String]) -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        process.arguments = arguments
        do {
            try process.run()
            process.waitUntilExit()
            return process.terminationStatus == 0
        } catch {
            return false
        }
    }
}
