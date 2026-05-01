import Foundation
import AppKit

enum LearningEventKind: String, Codable {
    case scoutNoop = "scout_noop"
    case learningDetected = "learning_detected"
    case candidateCreated = "candidate_created"
    case evalPassed = "eval_passed"
    case evalFailed = "eval_failed"
    case candidateProposed = "candidate_proposed"
    case mutationApplied = "mutation_applied"
    case mutationKept = "mutation_kept"
    case mutationDiscarded = "mutation_discarded"
    case rollbackApplied = "rollback_applied"
    case manualReviewRequired = "manual_review_required"
    case approvalRequired = "approval_required"
    case providerError = "provider_error"
    case cycleTimeout = "cycle_timeout"
    case dgmStage = "dgm_stage"
    case replayInfraFailure = "replay_infra_failure"
    case branchPromotion = "branch_promotion"
    case explorationSummary = "exploration_summary"
    case steppingStoneSaved = "stepping_stone_saved"
    case metaproductivityMilestone = "metaproductivity_milestone"
    case test = "test"
}

enum LearningSeverity: String, Codable, Comparable {
    case info
    case success
    case warning
    case critical

    static func < (lhs: LearningSeverity, rhs: LearningSeverity) -> Bool {
        let rank: [LearningSeverity: Int] = [.info: 1, .success: 2, .warning: 3, .critical: 4]
        return (rank[lhs] ?? 0) < (rank[rhs] ?? 0)
    }

    var menuSymbol: String {
        switch self {
        case .info: return "○"
        case .success: return "✓"
        case .warning: return "!"
        case .critical: return "⚠"
        }
    }

    var color: NSColor {
        switch self {
        case .info: return PillTheme.mint
        case .success: return PillTheme.mint
        case .warning: return PillTheme.warning
        case .critical: return PillTheme.error
        }
    }

    var icon: PixelIconKind {
        switch self {
        case .info: return .terminal
        case .success: return .check
        case .warning: return .debug
        case .critical: return .skull
        }
    }
}

struct LearningEvent: Codable {
    let version: Int
    let source: String
    let kind: LearningEventKind
    let timestamp: Int64
    let runId: String
    let candidateId: String?
    let title: String
    let summary: String
    let area: String?
    let severity: LearningSeverity?
    let status: String?
    let model: String?
    let evalSummary: String?
    let summaryPath: String?
    let sessionFile: String?
    let openCommand: String?
}

struct LearningSnapshot: Identifiable, Equatable {
    let id: String
    var candidateId: String?
    var title: String
    var summary: String
    var area: String?
    var severity: LearningSeverity
    var status: String?
    var model: String?
    var evalSummary: String?
    var summaryPath: String?
    var sessionFile: String?
    var openCommand: String?
    var lastEventKind: LearningEventKind
    var lastUpdated: Date

    var menuTitle: String {
        "\(severity.menuSymbol) \(area ?? "Pi Learning")"
    }

    var menuSubtitle: String {
        [singleLine(title), status, relativeTimestamp]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    var relativeTimestamp: String {
        let seconds = max(Int(Date().timeIntervalSince(lastUpdated)), 0)
        if seconds < 5 { return "just now" }
        if seconds < 60 { return "\(seconds)s ago" }
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes)m ago" }
        let hours = minutes / 60
        return "\(hours)h ago"
    }
}

struct LearningAggregate: Equatable {
    let severity: LearningSeverity
    let topLearning: LearningSnapshot?
    let pendingCount: Int

    static let idle = LearningAggregate(severity: .info, topLearning: nil, pendingCount: 0)
}

func singleLine(_ text: String) -> String {
    text
        .replacingOccurrences(of: "\n", with: " ")
        .replacingOccurrences(of: "\t", with: " ")
        .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

func truncate(_ value: String, limit: Int) -> String {
    guard value.count > limit else { return value }
    let end = value.index(value.startIndex, offsetBy: limit)
    return String(value[..<end]).trimmingCharacters(in: .whitespacesAndNewlines) + "…"
}
