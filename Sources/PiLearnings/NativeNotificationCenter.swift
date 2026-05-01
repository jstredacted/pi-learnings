import Foundation
import UserNotifications

@MainActor
final class NativeNotificationCenter: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()
    private let onActivate: @MainActor (LearningRoute) -> Void

    init(onActivate: @escaping @MainActor (LearningRoute) -> Void) {
        self.onActivate = onActivate
        super.init()
        center.delegate = self
    }

    func configure() {
        center.delegate = self
        center.getNotificationSettings { settings in
            DebugLog.write("initial notification settings authorizationStatus=\(settings.authorizationStatus.rawValue) alertSetting=\(settings.alertSetting.rawValue)")
        }
        center.requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error {
                DebugLog.write("notification authorization failed: \(error.localizedDescription)")
            } else {
                DebugLog.write("notification authorization granted=\(granted)")
            }
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                DebugLog.write("post-request notification settings authorizationStatus=\(settings.authorizationStatus.rawValue) alertSetting=\(settings.alertSetting.rawValue)")
            }
        }
    }

    func handleLaunchNotification(_ notification: Any) {
        // UNUserNotificationCenter handles activation through didReceive while the helper is running.
    }

    func handle(event: LearningEvent, learning: LearningSnapshot?) {
        guard shouldNotify(event) else { return }
        guard let learning else {
            DebugLog.write("skipped notification: no matching learning for runId=\(event.runId)")
            return
        }
        deliver(for: learning, event: event)
    }

    func preview(aggregate: LearningAggregate) {
        guard let learning = aggregate.topLearning else {
            deliver(
                title: "Pi Learnings",
                body: "Learning notifications are enabled.",
                threadIdentifier: "pi-learnings-preview",
                route: nil
            )
            return
        }
        deliver(for: learning, event: nil)
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        if let route = LearningRoute(userInfo: userInfo) {
            Task { @MainActor in
                DebugLog.write("notification clicked runId=\(route.runId) candidateId=\(route.candidateId ?? "none")")
                self.onActivate(route)
            }
        } else {
            DebugLog.write("notification clicked without route payload")
        }
        completionHandler()
    }

    private func shouldNotify(_ event: LearningEvent) -> Bool {
        switch event.kind {
        case .dgmStage, .scoutNoop:
            return false
        case .learningDetected, .candidateCreated, .candidateProposed, .mutationApplied, .mutationKept, .mutationDiscarded, .rollbackApplied, .manualReviewRequired, .evalPassed, .evalFailed, .approvalRequired, .providerError, .cycleTimeout, .replayInfraFailure, .branchPromotion, .explorationSummary, .steppingStoneSaved, .metaproductivityMilestone, .test:
            return true
        }
    }

    private func deliver(for learning: LearningSnapshot, event: LearningEvent?) {
        deliver(
            title: notificationTitle(for: learning, event: event),
            body: notificationBody(for: learning, event: event),
            threadIdentifier: "pi-learnings-\(learning.id)",
            route: LearningRoute(learning: learning)
        )
    }

    private func deliver(title: String, body: String, threadIdentifier: String, route: LearningRoute?) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.threadIdentifier = threadIdentifier
        content.sound = nil
        if let route {
            content.userInfo = route.userInfo
        }

        let request = UNNotificationRequest(
            identifier: "\(threadIdentifier)-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )

        center.add(request) { error in
            if let error {
                DebugLog.write("delivery failed: \(error.localizedDescription)")
            } else {
                DebugLog.write("delivered notification title=\(title) body=\(body)")
            }
        }
    }

    private func notificationTitle(for learning: LearningSnapshot, event: LearningEvent?) -> String {
        switch event?.kind ?? learning.lastEventKind {
        case .candidateCreated, .candidateProposed, .approvalRequired:
            return "Pi Learnings: candidate needs review"
        case .manualReviewRequired:
            return "Pi Learnings: manual review required"
        case .mutationApplied:
            return "Pi Learnings: mutation applied"
        case .mutationKept:
            return "Pi Learnings: mutation kept"
        case .mutationDiscarded:
            return "Pi Learnings: mutation discarded"
        case .rollbackApplied:
            return "Pi Learnings: rollback applied"
        case .evalPassed:
            return "Pi Learnings: candidate passed evals"
        case .evalFailed:
            return "Pi Learnings: candidate failed evals"
        case .providerError:
            return "Pi Learnings: provider error"
        case .cycleTimeout:
            return "Pi Learnings: scout timed out"
        case .replayInfraFailure:
            return "Pi Learnings: replay infra failure"
        case .branchPromotion:
            return "Pi Learnings: branch promoted"
        case .explorationSummary:
            return "Pi Learnings: exploration summary"
        case .steppingStoneSaved:
            return "Pi Learnings: stepping stone saved"
        case .metaproductivityMilestone:
            return "Pi Learnings: metaproductivity milestone"
        case .learningDetected:
            return "Pi Learnings: pattern detected"
        case .test:
            return "Pi Learnings: test notification"
        case .dgmStage, .scoutNoop:
            return "Pi Learnings"
        }
    }

    private func notificationBody(for learning: LearningSnapshot, event: LearningEvent?) -> String {
        var lines = [String]()
        lines.append(truncate(singleLine(learning.title), limit: 96))
        lines.append(truncate(singleLine(learning.summary), limit: 150))
        if let area = learning.area { lines.append("Area: \(area)") }
        if let eval = learning.evalSummary { lines.append("Evals: \(truncate(singleLine(eval), limit: 80))") }
        if let status = learning.status { lines.append("Status: \(status)") }
        return lines.joined(separator: "\n")
    }
}
