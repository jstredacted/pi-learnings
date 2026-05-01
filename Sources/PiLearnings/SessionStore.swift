import Combine
import Foundation

@MainActor
final class LearningStore: ObservableObject {
    @Published private(set) var learnings: [LearningSnapshot] = []
    @Published private(set) var aggregate: LearningAggregate = .idle

    private var learningMap: [String: LearningSnapshot] = [:]
    private var refreshTimer: Timer?

    init() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.pruneAndRefresh()
            }
        }
    }

    func apply(_ event: LearningEvent) {
        let id = event.candidateId ?? event.runId
        let snapshot = LearningSnapshot(
            id: id,
            candidateId: event.candidateId,
            title: event.title,
            summary: event.summary,
            area: event.area,
            severity: event.severity ?? severity(for: event.kind),
            status: event.status,
            model: event.model,
            evalSummary: event.evalSummary,
            summaryPath: event.summaryPath,
            sessionFile: event.sessionFile,
            openCommand: event.openCommand,
            lastEventKind: event.kind,
            lastUpdated: eventDate(for: event)
        )
        learningMap[id] = snapshot
        rebuildSnapshots()
    }

    var focusLearning: LearningSnapshot? {
        learnings.first
    }

    func learning(id: String) -> LearningSnapshot? {
        learningMap[id]
    }

    private func pruneAndRefresh() {
        let now = Date()
        let previousCount = learningMap.count
        learningMap = learningMap.filter { _, snapshot in
            now.timeIntervalSince(snapshot.lastUpdated) < 60 * 60 * 24
        }

        if learningMap.count != previousCount {
            rebuildSnapshots()
            return
        }

        rebuildSnapshots()
    }

    private func rebuildSnapshots() {
        let nextLearnings = learningMap.values.sorted(by: learningSort)

        let nextAggregate: LearningAggregate
        if let top = nextLearnings.first {
            let pending = nextLearnings.filter { learning in
                learning.status?.lowercased().contains("approval") == true ||
                learning.lastEventKind == .approvalRequired ||
                learning.lastEventKind == .candidateCreated
            }.count
            nextAggregate = LearningAggregate(
                severity: top.severity,
                topLearning: top,
                pendingCount: pending
            )
        } else {
            nextAggregate = .idle
        }

        if nextLearnings != learnings {
            learnings = nextLearnings
        }
        if nextAggregate != aggregate {
            aggregate = nextAggregate
        }
    }

    private func learningSort(lhs: LearningSnapshot, rhs: LearningSnapshot) -> Bool {
        if lhs.severity != rhs.severity {
            return lhs.severity > rhs.severity
        }
        return lhs.lastUpdated > rhs.lastUpdated
    }

    private func severity(for kind: LearningEventKind) -> LearningSeverity {
        switch kind {
        case .scoutNoop:
            return .info
        case .learningDetected, .candidateCreated, .candidateProposed, .approvalRequired, .manualReviewRequired, .explorationSummary, .steppingStoneSaved:
            return .warning
        case .evalPassed, .mutationApplied, .mutationKept, .branchPromotion, .metaproductivityMilestone, .test:
            return .success
        case .evalFailed, .providerError, .cycleTimeout, .rollbackApplied, .replayInfraFailure:
            return .critical
        case .mutationDiscarded, .dgmStage:
            return .info
        }
    }

    private func eventDate(for event: LearningEvent) -> Date {
        Date(timeIntervalSince1970: TimeInterval(event.timestamp) / 1000.0)
    }
}
