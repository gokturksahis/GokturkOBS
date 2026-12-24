import Foundation
import SwiftUI

enum AppRuntimeMode: Equatable {
    case production
    case challenge

    static func resolve(
        arguments: [String] = CommandLine.arguments,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Self {
        if arguments.contains("--challenge") || environment["GOKTURKOBS_CHALLENGE"] == "1" {
            return .challenge
        }
        return .production
    }

    static var current: Self {
        resolve()
    }
}

struct ChallengeAssignment: Identifiable, Equatable {
    let id: String
    let title: String
    let dueDate: Date
}

struct ChallengeProgress: Identifiable, Equatable {
    let subject: String
    let score: Double

    var id: String { subject }
}

enum ChallengePriorityResolver {
    static func orderedAssignments(
        _ assignments: [ChallengeAssignment],
        completedIDs: Set<String>
    ) -> [ChallengeAssignment] {
        assignments
            .filter { !completedIDs.contains($0.id) }
            .sorted { lhs, rhs in
                if Calendar.current.isDate(lhs.dueDate, inSameDayAs: rhs.dueDate) {
                    return lhs.title.localizedCompare(rhs.title) == .orderedAscending
                }
                return lhs.dueDate < rhs.dueDate
            }
    }

    static func subjectNeedingAttention(_ progress: [ChallengeProgress]) -> ChallengeProgress? {
        progress.min { lhs, rhs in
            if lhs.score == rhs.score {
                return lhs.subject.localizedCompare(rhs.subject) == .orderedAscending
            }
            return lhs.score < rhs.score
        }
    }
}

enum ChallengeSampleData {
    private static let calendar = Calendar(identifier: .gregorian)

    static let assignments: [ChallengeAssignment] = [
        ChallengeAssignment(id: "english-outline", title: "English outline", dueDate: date(dayOffset: 0)),
        ChallengeAssignment(id: "math-practice", title: "Math practice", dueDate: date(dayOffset: 0)),
        ChallengeAssignment(id: "science-reflection", title: "Science reflection", dueDate: date(dayOffset: 1))
    ]

    static let progress: [ChallengeProgress] = [
        ChallengeProgress(subject: "Mathematics", score: 62),
        ChallengeProgress(subject: "Science", score: 78),
        ChallengeProgress(subject: "English", score: 84)
    ]

    private static func date(dayOffset: Int) -> Date {
        calendar.date(byAdding: .day, value: dayOffset, to: calendar.startOfDay(for: .now)) ?? .now
    }
}

struct ChallengeExperienceView: View {
    private let assignments = ChallengePriorityResolver.orderedAssignments(
        ChallengeSampleData.assignments,
        completedIDs: []
    )

    private let attention = ChallengePriorityResolver.subjectNeedingAttention(ChallengeSampleData.progress)

    var body: some View {
        NavigationStack {
            List {
                if let attention {
                    Section("Focus") {
                        Label("Spend some time on \(attention.subject)", systemImage: "target")
                    }
                }

                Section("Today") {
                    ForEach(assignments) { assignment in
                        Label(assignment.title, systemImage: "checklist")
                    }
                }
            }
            .navigationTitle("Challenge")
        }
    }
}
