import AppKit

@MainActor
final class SoundPlayer {
    private var lastPlayedAt: [String: Date] = [:]

    func handle(_ event: LearningEvent) {
        let sound: SoundChoice?

        switch event.kind {
        case .test:
            sound = .system("Pop")
        case .learningDetected:
            sound = .system("Tink")
        case .candidateCreated, .candidateProposed, .approvalRequired, .manualReviewRequired, .mutationApplied, .mutationKept, .evalPassed, .branchPromotion, .explorationSummary, .metaproductivityMilestone:
            sound = .bundled("review-needed")
        case .providerError, .cycleTimeout, .rollbackApplied, .replayInfraFailure:
            sound = .bundled("system-unhealthy")
        case .evalFailed, .mutationDiscarded, .dgmStage, .steppingStoneSaved:
            sound = nil
        case .scoutNoop:
            sound = nil
        }

        guard let sound else { return }
        let dedupeKey = "\(event.kind.rawValue)-\(event.runId)-\(event.timestamp)"
        if lastPlayedAt[dedupeKey] != nil {
            return
        }
        lastPlayedAt[dedupeKey] = Date()
        play(sound)
        prune()
    }

    private func play(_ sound: SoundChoice) {
        switch sound {
        case .system(let name):
            NSSound(named: NSSound.Name(name))?.play()
        case .bundled(let resourceName):
            guard let url = Bundle.main.url(forResource: resourceName, withExtension: "aiff", subdirectory: "Sounds") else {
                DebugLog.write("sound resource missing: \(resourceName).aiff")
                return
            }
            guard let sound = NSSound(contentsOf: url, byReference: true) else {
                DebugLog.write("sound resource failed to load: \(url.path)")
                return
            }
            sound.play()
        }
    }

    private func prune() {
        let cutoff = Date().addingTimeInterval(-120)
        lastPlayedAt = lastPlayedAt.filter { $0.value > cutoff }
    }
}

enum SoundChoice {
    case system(String)
    case bundled(String)
}
