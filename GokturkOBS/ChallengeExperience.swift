import SwiftUI

enum AppRuntimeMode: Equatable {
    case production
    case challenge

    static func resolve(
        arguments: [String] = ProcessInfo.processInfo.arguments,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Self {
        if arguments.contains("--challenge") || environment["GOKTURKOBS_CHALLENGE"] == "1" {
            return .challenge
        }
        return .production
    }

    static var current: Self { resolve() }
}

enum ChallengeSection: String, CaseIterable, Identifiable {
    case today
    case schedule
    case assignments
    case progress
    case about

    var id: Self { self }

    var title: String {
        switch self {
        case .today: "Today"
        case .schedule: "Schedule"
        case .assignments: "Assignments"
        case .progress: "Progress"
        case .about: "About"
        }
    }

    var systemImage: String {
        switch self {
        case .today: "sparkles"
        case .schedule: "calendar"
        case .assignments: "checklist"
        case .progress: "chart.bar.xaxis"
        case .about: "info.circle"
        }
    }
}

struct ChallengeLesson: Identifiable, Equatable {
    enum State: Equatable {
        case completed
        case current
        case upcoming
    }

    let id: String
    let subject: String
    let topic: String
    let teacher: String
    let room: String
    let time: String
    let state: State
}

struct ChallengeAssignment: Identifiable, Equatable {
    enum Urgency: Int, Comparable {
        case later
        case soon
        case today

        static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    let id: String
    let title: String
    let subject: String
    let due: String
    let duration: String
    let urgency: Urgency
}

struct ChallengeSubjectProgress: Identifiable, Equatable {
    let id: String
    let subject: String
    let score: Int
    let change: Int
    let focus: String
}

enum ChallengePriorityResolver {
    static func orderedAssignments(
        _ assignments: [ChallengeAssignment],
        completedIDs: Set<String>
    ) -> [ChallengeAssignment] {
        assignments
            .filter { !completedIDs.contains($0.id) }
            .sorted {
                if $0.urgency != $1.urgency {
                    return $0.urgency > $1.urgency
                }
                return $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }
    }

    static func subjectNeedingAttention(
        _ subjects: [ChallengeSubjectProgress]
    ) -> ChallengeSubjectProgress? {
        subjects.min {
            if $0.score != $1.score { return $0.score < $1.score }
            return $0.subject.localizedStandardCompare($1.subject) == .orderedAscending
        }
    }
}

enum ChallengeSampleData {
    static let lessons = [
        ChallengeLesson(
            id: "science",
            subject: "Science",
            topic: "Energy transformations",
            teacher: "Ms. Parker",
            room: "Lab 2",
            time: "9:00–9:45",
            state: .completed
        ),
        ChallengeLesson(
            id: "mathematics",
            subject: "Mathematics",
            topic: "Linear relationships",
            teacher: "Mr. Carter",
            room: "Room 12",
            time: "10:00–10:45",
            state: .current
        ),
        ChallengeLesson(
            id: "english",
            subject: "English",
            topic: "Building an argument",
            teacher: "Ms. Reed",
            room: "Room 8",
            time: "11:00–11:45",
            state: .upcoming
        ),
        ChallengeLesson(
            id: "history",
            subject: "History",
            topic: "Industrial change",
            teacher: "Mr. Brooks",
            room: "Room 15",
            time: "1:00–1:45",
            state: .upcoming
        )
    ]

    static let assignments = [
        ChallengeAssignment(
            id: "math-practice",
            title: "Linear graphs practice",
            subject: "Mathematics",
            due: "Due today",
            duration: "25 min",
            urgency: .today
        ),
        ChallengeAssignment(
            id: "english-outline",
            title: "Essay outline",
            subject: "English",
            due: "Due tomorrow",
            duration: "35 min",
            urgency: .soon
        ),
        ChallengeAssignment(
            id: "science-reflection",
            title: "Lab reflection",
            subject: "Science",
            due: "Due Friday",
            duration: "20 min",
            urgency: .later
        )
    ]

    static let progress = [
        ChallengeSubjectProgress(
            id: "math",
            subject: "Mathematics",
            score: 72,
            change: 4,
            focus: "Revisit multi-step equations"
        ),
        ChallengeSubjectProgress(
            id: "science",
            subject: "Science",
            score: 88,
            change: 3,
            focus: "Keep practicing explanations"
        ),
        ChallengeSubjectProgress(
            id: "english",
            subject: "English",
            score: 81,
            change: -1,
            focus: "Use evidence more precisely"
        ),
        ChallengeSubjectProgress(
            id: "history",
            subject: "History",
            score: 85,
            change: 5,
            focus: "Continue source analysis"
        )
    ]
}

struct ChallengeExperienceView: View {
    @State private var selection: ChallengeSection? = .today
    @State private var completedAssignmentIDs: Set<String> = []

    var body: some View {
        NavigationSplitView {
            List(ChallengeSection.allCases, selection: $selection) { section in
                Label(section.title, systemImage: section.systemImage)
                    .tag(section)
            }
            .navigationTitle("Study Compass")
            .safeAreaInset(edge: .bottom) {
                ChallengePrivacyBadge()
                    .padding(10)
            }
            .navigationSplitViewColumnWidth(min: 190, ideal: 220, max: 260)
        } detail: {
            detail
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 760, minHeight: 560)
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case .today:
            ChallengeTodayView(
                completedAssignmentIDs: $completedAssignmentIDs,
                navigate: { selection = $0 }
            )
        case .schedule:
            ChallengeScheduleView()
        case .assignments:
            ChallengeAssignmentsView(completedAssignmentIDs: $completedAssignmentIDs)
        case .progress:
            ChallengeProgressView()
        case .about:
            ChallengeAboutView()
        case nil:
            ContentUnavailableView("Choose a section", systemImage: "sidebar.left")
        }
    }
}

private struct ChallengePrivacyBadge: View {
    var body: some View {
        Label("Offline sample data", systemImage: "lock.shield")
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("Privacy: this experience uses offline sample data")
    }
}

private struct ChallengeTodayView: View {
    @Binding var completedAssignmentIDs: Set<String>
    let navigate: (ChallengeSection) -> Void

    private var assignments: [ChallengeAssignment] {
        ChallengePriorityResolver.orderedAssignments(
            ChallengeSampleData.assignments,
            completedIDs: completedAssignmentIDs
        )
    }

    private var attentionSubject: ChallengeSubjectProgress? {
        ChallengePriorityResolver.subjectNeedingAttention(ChallengeSampleData.progress)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Good morning, Alex")
                        .font(.largeTitle.bold())
                    Text("Here is what deserves your attention next.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: 14) { summaryCards }
                    VStack(spacing: 14) { summaryCards }
                }

                ChallengeSectionHeader(
                    title: "Your next steps",
                    subtitle: "A focused plan based on time, deadlines, and recent results."
                )

                VStack(spacing: 12) {
                    if let current = ChallengeSampleData.lessons.first(where: { $0.state == .current }) {
                        ChallengePriorityRow(
                            number: 1,
                            title: "Continue \(current.subject)",
                            detail: "\(current.topic) · ends at 10:45",
                            systemImage: "clock.fill",
                            tint: .blue
                        )
                    }
                    if let first = assignments.first {
                        ChallengePriorityRow(
                            number: 2,
                            title: first.title,
                            detail: "\(first.subject) · \(first.due.lowercased()) · \(first.duration)",
                            systemImage: "checklist",
                            tint: .orange
                        )
                    }
                    if let attentionSubject {
                        ChallengePriorityRow(
                            number: 3,
                            title: "Strengthen \(attentionSubject.subject)",
                            detail: attentionSubject.focus,
                            systemImage: "scope",
                            tint: .purple
                        )
                    }
                }

                HStack(spacing: 12) {
                    Button("Review assignments") { navigate(.assignments) }
                        .buttonStyle(.borderedProminent)
                    Button("See progress") { navigate(.progress) }
                        .buttonStyle(.bordered)
                }
            }
            .padding(28)
            .frame(maxWidth: 960, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .navigationTitle("Today")
    }

    @ViewBuilder
    private var summaryCards: some View {
        ChallengeSummaryCard(
            title: "Now",
            value: "Mathematics",
            detail: "Linear relationships · Room 12",
            systemImage: "clock.fill",
            tint: .blue
        ) { navigate(.schedule) }
        ChallengeSummaryCard(
            title: "Due next",
            value: assignments.first?.title ?? "All caught up",
            detail: assignments.first.map { "\($0.due) · \($0.duration)" } ?? "No pending assignments",
            systemImage: "checkmark.circle",
            tint: .orange
        ) { navigate(.assignments) }
        ChallengeSummaryCard(
            title: "Focus subject",
            value: attentionSubject?.subject ?? "No focus needed",
            detail: attentionSubject?.focus ?? "Your results are balanced",
            systemImage: "chart.line.uptrend.xyaxis",
            tint: .purple
        ) { navigate(.progress) }
    }
}

private struct ChallengeSummaryCard: View {
    let title: String
    let value: String
    let detail: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Label(title, systemImage: systemImage)
                    .font(.headline)
                    .foregroundStyle(tint)
                Text(value)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(detail)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 140, alignment: .topLeading)
            .appCardSurface(cornerRadius: 14)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Opens the related section")
    }
}

private struct ChallengePriorityRow: View {
    let number: Int
    let title: String
    let detail: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(spacing: 14) {
            Text(number, format: .number)
                .font(.headline.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 26)
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .appCardSurface(cornerRadius: 12)
        .accessibilityElement(children: .combine)
    }
}

private struct ChallengeScheduleView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ChallengeSectionHeader(
                    title: "Tuesday",
                    subtitle: "Four lessons, with a clear view of what is happening now."
                )
                VStack(spacing: 0) {
                    ForEach(ChallengeSampleData.lessons) { lesson in
                        HStack(spacing: 14) {
                            Image(systemName: marker(for: lesson.state))
                                .foregroundStyle(color(for: lesson.state))
                                .accessibilityHidden(true)
                            Text(lesson.time)
                                .font(.callout.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 94, alignment: .leading)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(lesson.subject)
                                    .font(.headline)
                                Text("\(lesson.topic) · \(lesson.teacher)")
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(lesson.room)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                            if lesson.state == .current {
                                Text("NOW")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.blue)
                                    .accessibilityLabel("Current lesson")
                            }
                        }
                        .padding(.vertical, 14)
                        .accessibilityElement(children: .combine)
                        if lesson.id != ChallengeSampleData.lessons.last?.id {
                            Divider()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .appCardSurface(cornerRadius: 14)
            }
            .padding(28)
            .frame(maxWidth: 900, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .navigationTitle("Schedule")
    }

    private func marker(for state: ChallengeLesson.State) -> String {
        switch state {
        case .completed: "checkmark.circle.fill"
        case .current: "circle.inset.filled"
        case .upcoming: "circle"
        }
    }

    private func color(for state: ChallengeLesson.State) -> Color {
        switch state {
        case .completed: .green
        case .current: .blue
        case .upcoming: .secondary
        }
    }
}

private struct ChallengeAssignmentsView: View {
    @Binding var completedAssignmentIDs: Set<String>

    private var pending: [ChallengeAssignment] {
        ChallengePriorityResolver.orderedAssignments(
            ChallengeSampleData.assignments,
            completedIDs: completedAssignmentIDs
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ChallengeSectionHeader(
                    title: pending.isEmpty ? "You are all caught up" : "\(pending.count) assignments remaining",
                    subtitle: "Mark an item complete to update the plan across the app."
                )

                VStack(spacing: 12) {
                    ForEach(ChallengeSampleData.assignments) { assignment in
                        let isCompleted = completedAssignmentIDs.contains(assignment.id)
                        Button {
                            withAnimation(.snappy) {
                                if isCompleted {
                                    completedAssignmentIDs.remove(assignment.id)
                                } else {
                                    completedAssignmentIDs.insert(assignment.id)
                                }
                            }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(isCompleted ? Color.green : urgencyColor(assignment.urgency))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(assignment.title)
                                        .font(.headline)
                                        .strikethrough(isCompleted)
                                        .foregroundStyle(isCompleted ? .secondary : .primary)
                                    Text("\(assignment.subject) · \(assignment.due) · \(assignment.duration)")
                                        .font(.callout)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(16)
                            .contentShape(Rectangle())
                            .appCardSurface(cornerRadius: 12)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(assignment.title), \(assignment.subject), \(assignment.due)")
                        .accessibilityValue(isCompleted ? "Completed" : "Not completed")
                        .accessibilityHint(isCompleted ? "Marks this assignment incomplete" : "Marks this assignment complete")
                    }
                }
            }
            .padding(28)
            .frame(maxWidth: 900, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .navigationTitle("Assignments")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Reset", systemImage: "arrow.counterclockwise") {
                    withAnimation(.snappy) {
                        completedAssignmentIDs.removeAll()
                    }
                }
                .disabled(completedAssignmentIDs.isEmpty)
            }
        }
    }

    private func urgencyColor(_ urgency: ChallengeAssignment.Urgency) -> Color {
        switch urgency {
        case .today: .orange
        case .soon: .blue
        case .later: .secondary
        }
    }
}

private struct ChallengeProgressView: View {
    private var attentionSubject: ChallengeSubjectProgress? {
        ChallengePriorityResolver.subjectNeedingAttention(ChallengeSampleData.progress)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ChallengeSectionHeader(
                    title: "Progress with context",
                    subtitle: "Results point to a next action instead of stopping at a score."
                )

                if let attentionSubject {
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Recommended focus: \(attentionSubject.subject)")
                                .font(.headline)
                            Text(attentionSubject.focus)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "scope")
                            .font(.title2)
                            .foregroundStyle(.purple)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCardSurface(cornerRadius: 14)
                }

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 260), spacing: 14)],
                    spacing: 14
                ) {
                    ForEach(ChallengeSampleData.progress) { subject in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(subject.subject)
                                    .font(.headline)
                                Spacer()
                                Text(subject.score, format: .percent.scale(1))
                                    .font(.title2.weight(.semibold).monospacedDigit())
                            }
                            ProgressView(value: Double(subject.score), total: 100)
                                .tint(subject.id == attentionSubject?.id ? .purple : .blue)
                            Label(
                                subject.change >= 0 ? "\(subject.change)% since last check" : "\(abs(subject.change))% lower than last check",
                                systemImage: subject.change >= 0 ? "arrow.up.right" : "arrow.down.right"
                            )
                            .font(.caption)
                            .foregroundStyle(subject.change >= 0 ? .green : .orange)
                            Text(subject.focus)
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, minHeight: 158, alignment: .topLeading)
                        .appCardSurface(cornerRadius: 14)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .padding(28)
            .frame(maxWidth: 900, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .navigationTitle("Progress")
    }
}

private struct ChallengeAboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "graduationcap.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.blue)
                        .accessibilityHidden(true)
                    Text("Study Compass")
                        .font(.largeTitle.bold())
                    Text("A calm, focused home for the school day.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                ChallengeAboutRow(
                    systemImage: "lock.shield",
                    title: "Private by design",
                    detail: "This challenge experience uses fictional data stored in the app. It never signs in or connects to a server."
                )
                ChallengeAboutRow(
                    systemImage: "scope",
                    title: "Built around the next action",
                    detail: "Schedule, deadlines, and progress become one short, understandable plan."
                )
                ChallengeAboutRow(
                    systemImage: "accessibility",
                    title: "Designed for access",
                    detail: "The interface uses semantic text styles, adaptable layouts, clear labels, and more than color alone."
                )

                Text("Challenge Edition · Fictional student and school data")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(32)
            .frame(maxWidth: 760, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .navigationTitle("About")
    }
}

private struct ChallengeAboutRow: View {
    let systemImage: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(.blue)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct ChallengeSectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.title2.bold())
            Text(subtitle)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
