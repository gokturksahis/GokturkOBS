import SwiftUI
import Charts
import Foundation

struct StudentProfile: Codable {
    let stuNo: String
    let classId: String
    let name: String
    let photoURL: URL?
    var stuType: String? = nil
    var parentName: String? = nil
}

struct ExamDashboard: Codable {
    let success: Bool
    let exams: [StudentExam]
    let kpi: ExamKPI?
    let lessonSuccess: [ExamLessonSuccess]
    let trend: JSONValue?
    let lessons: [JSONValue]

    init(exams: [StudentExam]) {
        success = true
        self.exams = exams
        kpi = nil
        lessonSuccess = []
        trend = nil
        lessons = []
    }

    init(exams: [StudentExam], preserving metadata: ExamDashboard) {
        success = metadata.success
        self.exams = exams
        kpi = metadata.kpi
        lessonSuccess = metadata.lessonSuccess
        trend = metadata.trend
        lessons = metadata.lessons
    }

    enum CodingKeys: String, CodingKey {
        case success, exams, kpi, lessonSuccess, trend, lessons
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        success = try container.decode(Bool.self, forKey: .success)
        exams = try container.decodeIfPresent([StudentExam].self, forKey: .exams) ?? []
        kpi = try container.decodeIfPresent(ExamKPI.self, forKey: .kpi)
        lessonSuccess = (try? container.decode([ExamLessonSuccess].self, forKey: .lessonSuccess)) ?? []
        trend = try container.decodeIfPresent(JSONValue.self, forKey: .trend)
        lessons = (try? container.decode([JSONValue].self, forKey: .lessons)) ?? []
    }

    func lessonName(at index: Int) -> String {
        guard lessons.indices.contains(index) else { return "Ders \(index + 1)" }
        let item = lessons[index]
        if let name = item.stringValue { return name }
        for key in ["lesson", "name", "lessonName", "title"] {
            if let name = item[key]?.stringValue { return name }
        }
        return "Ders \(index + 1)"
    }

    var normalizedTrendPoints: [Double] {
        guard let points = trend?["point"], case .array(let values) = points else { return [] }
        return values.compactMap(\.numberValue)
    }
}

struct StudentExam: Codable, Identifiable {
    let examId: String
    let examName: String
    let examDate: String
    let point: Double
    let net: Double
    let dogru: Int
    let yanlis: Int
    let bos: Int
    let questionCount: Int
    let successRate: Double
    let TD: Double?
    let GD: Double?
    let SD: Double?
    let examType: String

    var id: String { examId }

    enum CodingKeys: String, CodingKey {
        case examId, examName, examDate, point, net, dogru, yanlis, bos
        case questionCount, successRate, TD, GD, SD, examType
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        examId = (try? container.decode(String.self, forKey: .examId))
            ?? String((try? container.decode(Int.self, forKey: .examId)) ?? 0)
        examName = try container.decodeIfPresent(String.self, forKey: .examName) ?? "Sınav"
        examDate = try container.decodeIfPresent(String.self, forKey: .examDate) ?? ""
        point = container.decodeNumber(forKey: .point) ?? 0
        net = container.decodeNumber(forKey: .net) ?? 0
        dogru = container.decodeInteger(forKey: .dogru) ?? 0
        yanlis = container.decodeInteger(forKey: .yanlis) ?? 0
        bos = container.decodeInteger(forKey: .bos) ?? 0
        questionCount = container.decodeInteger(forKey: .questionCount) ?? dogru + yanlis + bos
        successRate = container.decodeNumber(forKey: .successRate) ?? 0
        TD = container.decodeNumber(forKey: .TD)
        GD = container.decodeNumber(forKey: .GD)
        SD = container.decodeNumber(forKey: .SD)
        examType = try container.decodeIfPresent(String.self, forKey: .examType) ?? "SBS"
    }

    init(indexRecord: WebExamRecord) {
        examId = indexRecord.sinavKod
        examName = indexRecord.sinavAd
        examDate = indexRecord.sinavTarih ?? ""
        point = indexRecord.point ?? 0
        net = indexRecord.net ?? 0
        dogru = indexRecord.correct ?? 0
        yanlis = indexRecord.incorrect ?? 0
        bos = indexRecord.blank ?? 0
        questionCount = indexRecord.questionCount ?? dogru + yanlis + bos
        successRate = indexRecord.successRate ?? 0
        TD = nil; GD = nil; SD = nil
        examType = indexRecord.examType
    }

    init(taramaExam: TaramaExam) {
        examId = taramaExam.examCode
        examName = taramaExam.name
        examDate = taramaExam.date ?? ""
        point = taramaExam.point ?? 0
        net = 0
        dogru = 0
        yanlis = 0
        bos = 0
        questionCount = 0
        successRate = 0
        TD = nil; GD = nil; SD = nil
        examType = taramaExam.examType
    }
}

struct WebExamRecord: Decodable, Identifiable, Hashable {
    let sinavKod: String
    let sinavAd: String
    let sinavTarih: String?
    let examType: String
    let point: Double?
    let net: Double?
    let correct: Int?
    let incorrect: Int?
    let blank: Int?
    let questionCount: Int?
    let successRate: Double?
    var id: String { "\(examType)|\(sinavKod)" }

    private enum CodingKeys: String, CodingKey {
        case sinavKod, sinavAd, sinavTarih, examType, point, net
        case correct = "dogru", incorrect = "yanlis", blank = "bos", questionCount, successRate
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        sinavKod = (try? values.decode(String.self, forKey: .sinavKod))
            ?? String((try? values.decode(Int.self, forKey: .sinavKod)) ?? 0)
        sinavAd = try values.decodeIfPresent(String.self, forKey: .sinavAd) ?? "Sınav"
        sinavTarih = try values.decodeIfPresent(String.self, forKey: .sinavTarih)
        examType = (try values.decodeIfPresent(String.self, forKey: .examType) ?? "").uppercased()
        point = values.decodeNumber(forKey: .point)
        net = values.decodeNumber(forKey: .net)
        correct = values.decodeInteger(forKey: .correct)
        incorrect = values.decodeInteger(forKey: .incorrect)
        blank = values.decodeInteger(forKey: .blank)
        questionCount = values.decodeInteger(forKey: .questionCount)
        successRate = values.decodeNumber(forKey: .successRate)
    }
}

struct ExamKPI: Codable {
    let examCount: Int?
    let avgPoint: Double?
    let lastPoint: Double?
    let lastPointDelta: Double?
    let maxPoint: Double?
    let maxPointExamName: String?
    let avgSuccess: Double?
    let bestLesson: ExamLessonSuccess?
    let worstLesson: ExamLessonSuccess?

    enum CodingKeys: String, CodingKey {
        case examCount, avgPoint, lastPoint, lastPointDelta, maxPoint
        case maxPointExamName, avgSuccess, bestLesson, worstLesson
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        examCount = container.decodeInteger(forKey: .examCount)
        avgPoint = container.decodeNumber(forKey: .avgPoint)
        lastPoint = container.decodeNumber(forKey: .lastPoint)
        lastPointDelta = container.decodeNumber(forKey: .lastPointDelta)
        maxPoint = container.decodeNumber(forKey: .maxPoint)
        maxPointExamName = try container.decodeIfPresent(String.self, forKey: .maxPointExamName)
        avgSuccess = container.decodeNumber(forKey: .avgSuccess)
        bestLesson = try container.decodeIfPresent(ExamLessonSuccess.self, forKey: .bestLesson)
        worstLesson = try container.decodeIfPresent(ExamLessonSuccess.self, forKey: .worstLesson)
    }
}

struct ExamLessonSuccess: Codable, Identifiable {
    let lesson: String
    let successRate: Double
    var id: String { lesson }

    enum CodingKeys: String, CodingKey { case lesson, successRate }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        lesson = try container.decodeIfPresent(String.self, forKey: .lesson) ?? "Ders"
        successRate = container.decodeNumber(forKey: .successRate) ?? 0
    }
}

enum JSONValue: Codable, Equatable {
    case string(String)
    case number(Double)
    case bool(Bool)
    case object([String: JSONValue])
    case array([JSONValue])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([String: JSONValue].self) {
            self = .object(value)
        } else if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
        } else {
            self = .null
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value): try container.encode(value)
        case .number(let value): try container.encode(value)
        case .bool(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .null: try container.encodeNil()
        }
    }

    var stringValue: String? {
        if case .string(let value) = self { return value }
        return nil
    }

    var numberValue: Double? {
        switch self {
        case .number(let value): return value
        case .string(let value): return Double(value.replacingOccurrences(of: ",", with: "."))
        default: return nil
        }
    }

    subscript(key: String) -> JSONValue? {
        guard case .object(let values) = self else { return nil }
        return values[key]
    }
}

fileprivate struct ExamTopicAnalysis: Identifiable {
    let lesson: String
    let topic: String
    let questionCount: Int?
    let correct: Int?
    let wrong: Int?
    let successRate: Double?

    var id: String { "\(lesson)|\(topic)" }
}

fileprivate struct ExamLessonAnalysis: Identifiable {
    let lesson: String
    let topics: [ExamTopicAnalysis]

    var id: String { lesson }
    var questionCount: Int? { total(for: \.questionCount) }
    var correct: Int? { total(for: \.correct) }
    var wrong: Int? { total(for: \.wrong) }
    var successRate: Double? {
        if let questionCount, questionCount > 0, let correct {
            return Double(correct) / Double(questionCount) * 100
        }
        let rates = topics.compactMap(\.successRate)
        return rates.isEmpty ? nil : rates.reduce(0, +) / Double(rates.count)
    }

    private func total(for keyPath: KeyPath<ExamTopicAnalysis, Int?>) -> Int? {
        let values = topics.compactMap { $0[keyPath: keyPath] }
        return values.isEmpty ? nil : values.reduce(0, +)
    }
}

struct ExamSchoolReport: Codable {
    private static let examLessons = [
        "TÜRKÇE",
        "MATEMATİK",
        "FEN VE TEKN.",
        "SOSYAL BİL.",
        "Y.DİL",
        "DİN. KÜL."
    ]

    let success: Bool
    let data: [String: JSONValue]
    let subanal: JSONValue?
    let graphs: JSONValue?
    private let lessonAnalyses: [ExamLessonAnalysis]

    enum CodingKeys: String, CodingKey { case success, data, subanal, graphs }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        success = try container.decode(Bool.self, forKey: .success)
        data = (try? container.decode([String: JSONValue].self, forKey: .data)) ?? [:]
        subanal = try container.decodeIfPresent(JSONValue.self, forKey: .subanal)
        graphs = try container.decodeIfPresent(JSONValue.self, forKey: .graphs)
        lessonAnalyses = Self.parseLessonAnalyses(from: subanal)
    }

    fileprivate func achievementAnalyses() -> [ExamLessonAnalysis] {
        lessonAnalyses
    }

    private static func parseLessonAnalyses(from value: JSONValue?) -> [ExamLessonAnalysis] {
        guard let value else { return [] }
        var rows: [ExamTopicAnalysis] = []
        collectTopicRows(from: value, inheritedLesson: nil, into: &rows)

        var lessonOrder: [String] = []
        var grouped: [String: [ExamTopicAnalysis]] = [:]
        for row in rows {
            if grouped[row.lesson] == nil {
                lessonOrder.append(row.lesson)
            }
            if let index = grouped[row.lesson]?.firstIndex(where: { $0.topic == row.topic }) {
                let existing = grouped[row.lesson]?[index]
                grouped[row.lesson]?[index] = ExamTopicAnalysis(
                    lesson: row.lesson,
                    topic: row.topic,
                    questionCount: combined(existing?.questionCount, row.questionCount),
                    correct: combined(existing?.correct, row.correct),
                    wrong: combined(existing?.wrong, row.wrong),
                    successRate: combinedRate(existing, row)
                )
            } else {
                grouped[row.lesson, default: []].append(row)
            }
        }

        return lessonOrder.compactMap { lesson in
            guard let topics = grouped[lesson], !topics.isEmpty else { return nil }
            return ExamLessonAnalysis(lesson: lesson, topics: topics)
        }
    }

    private static func collectTopicRows(
        from value: JSONValue,
        inheritedLesson: String?,
        into rows: inout [ExamTopicAnalysis]
    ) {
        switch value {
        case .array(let values):
            for child in values {
                collectTopicRows(from: child, inheritedLesson: inheritedLesson, into: &rows)
            }
        case .object(let fields):
            let lesson = string(in: fields, keys: ["lesson", "ders", "dersAd", "lessonName"])
                ?? inheritedLesson
                ?? "Diğer"
            let topic = string(in: fields, keys: ["konuAd", "konu", "kazanim", "kazanım", "topic"])
            let questionCount = integer(in: fields, keys: ["SSay", "soruSayisi", "questionCount"])
            let correct = integer(in: fields, keys: ["Dog", "dogru", "correct"])
            let wrong = integer(in: fields, keys: ["Yan", "yanlis", "yanlış", "wrong"])
            let successRate = number(in: fields, keys: ["Bas", "basari", "başarı", "successRate"])

            if let topic, questionCount != nil || correct != nil || wrong != nil || successRate != nil {
                rows.append(
                    ExamTopicAnalysis(
                        lesson: lesson,
                        topic: topic,
                        questionCount: questionCount,
                        correct: correct,
                        wrong: wrong,
                        successRate: successRate
                    )
                )
                return
            }

            for child in fields.values {
                collectTopicRows(from: child, inheritedLesson: lesson == "Diğer" ? inheritedLesson : lesson, into: &rows)
            }
        case .string, .number, .bool, .null:
            break
        }
    }

    private static func string(in fields: [String: JSONValue], keys: [String]) -> String? {
        guard let text = value(in: fields, keys: keys)?.stringValue?
            .trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        return text
    }

    private static func integer(in fields: [String: JSONValue], keys: [String]) -> Int? {
        guard let number = value(in: fields, keys: keys)?.numberValue else { return nil }
        return Int(number.rounded())
    }

    private static func number(in fields: [String: JSONValue], keys: [String]) -> Double? {
        value(in: fields, keys: keys)?.numberValue
    }

    private static func value(in fields: [String: JSONValue], keys: [String]) -> JSONValue? {
        for key in keys {
            if let exact = fields[key] { return exact }
            if let match = fields.first(where: { $0.key.localizedCaseInsensitiveCompare(key) == .orderedSame }) {
                return match.value
            }
        }
        return nil
    }

    private static func combined(_ first: Int?, _ second: Int?) -> Int? {
        guard first != nil || second != nil else { return nil }
        return (first ?? 0) + (second ?? 0)
    }

    private static func combinedRate(_ first: ExamTopicAnalysis?, _ second: ExamTopicAnalysis) -> Double? {
        guard let first else { return second.successRate }
        if let firstCount = first.questionCount,
           let secondCount = second.questionCount,
           firstCount + secondCount > 0,
           let firstRate = first.successRate,
           let secondRate = second.successRate {
            return (firstRate * Double(firstCount) + secondRate * Double(secondCount))
                / Double(firstCount + secondCount)
        }
        return second.successRate ?? first.successRate
    }

    func subjectResults() -> [ExamSubjectResult] {
        (1...6).compactMap { index in
            let reportedQuestions = data.intValue("SR\(index)") ?? 0
            let correct = data.intValue("D\(index)") ?? 0
            let wrong = data.intValue("Y\(index)") ?? 0
            let reportedBlank = data.intValue("B\(index)")
            let blank = reportedBlank ?? max(reportedQuestions - correct - wrong, 0)
            let questions = reportedQuestions > 0 ? reportedQuestions : correct + wrong + blank
            let net = data.numberValue("N\(index)") ?? Double(correct) - Double(wrong) / 3
            guard questions > 0 || correct > 0 || wrong > 0 || blank > 0 || data["SC\(index)"] != nil else { return nil }
            return ExamSubjectResult(
                lesson: Self.examLessons[index - 1],
                index: index,
                questionCount: questions,
                correct: correct,
                wrong: wrong,
                blank: blank,
                net: net,
                questions: questionAnalysis(index: index)
            )
        }
    }

    var score: Double? { data.numberValue("Puan") }
    var totalNet: Double? { data.numberValue("N7") }
    var totalCorrect: Int? { data.intValue("D7") }
    var totalWrong: Int? { data.intValue("Y7") }
    var totalQuestions: Int? {
        let reported = data.intValue("SR7") ?? 0
        if reported > 0 { return reported }
        guard let correct = totalCorrect, let wrong = totalWrong else { return nil }
        return correct + wrong + (data.intValue("B7") ?? 0)
    }
    var totalBlank: Int? {
        if let blank = data.intValue("B7") { return blank }
        guard let totalQuestions, let totalCorrect, let totalWrong else { return nil }
        return max(totalQuestions - totalCorrect - totalWrong, 0)
    }
    var classRank: Int? { data.intValue("SD") }
    var generalRank: Int? { data.intValue("GD") }
    var institutionAverage: Double? {
        for key in ["KurumOrt", "kurumOrtalamasi", "kurumOrtalaması", "institutionAverage", "schoolAverage", "KO"] {
            if let value = data[key]?.numberValue { return value }
        }
        return Self.findInstitutionAverage(in: graphs)
    }

    private static func findInstitutionAverage(in value: JSONValue?) -> Double? {
        guard let value else { return nil }
        switch value {
        case .object(let fields):
            for (key, child) in fields where key.localizedCaseInsensitiveContains("kurum") || key.localizedCaseInsensitiveContains("school") || key.localizedCaseInsensitiveContains("institution") {
                if let number = child.numberValue { return number }
            }
            return fields.values.lazy.compactMap { findInstitutionAverage(in: $0) }.first
        case .array(let values):
            return values.lazy.compactMap { findInstitutionAverage(in: $0) }.first
        case .string, .number, .bool, .null:
            return nil
        }
    }

    func questionAnalysis(index: Int) -> [ExamQuestion] {
        let correctKey = Array(data.stringValue("SC\(index)") ?? "")
        let studentKey = Array(data.stringValue("OC\(index)") ?? "")
        let expectedCount = data.intValue("SR\(index)") ?? 0
        let count = max(expectedCount, correctKey.count, studentKey.count)
        guard count > 0 else { return [] }

        return (0..<count).map { offset in
            let correct = correctKey.indices.contains(offset) ? correctKey[offset] : nil
            let response = studentKey.indices.contains(offset) ? studentKey[offset] : nil
            let isBlank = response == nil || response!.isWhitespace
            let status: AnswerStatus = isBlank ? .blank : (response!.isUppercase ? .correct : .wrong)
            let answer = isBlank ? nil : String(response!).uppercased()
            return ExamQuestion(
                questionNumber: offset + 1,
                correctAnswer: correct.map(String.init),
                studentAnswer: answer,
                status: status
            )
        }
    }
}

enum AnswerStatus: String, Codable {
    case correct
    case wrong
    case blank
}

struct ExamQuestion: Identifiable, Codable {
    let questionNumber: Int
    let correctAnswer: String?
    let studentAnswer: String?
    let status: AnswerStatus
    var id: Int { questionNumber }
}

struct ExamSubjectResult: Identifiable {
    let lesson: String
    let index: Int
    let questionCount: Int
    let correct: Int
    let wrong: Int
    let blank: Int
    let net: Double
    let questions: [ExamQuestion]
    var id: Int { index }

    var answerCountsMatchSummary: Bool? {
        guard !questions.isEmpty else { return nil }
        var correctAnswers = 0
        var wrongAnswers = 0
        var blankAnswers = 0
        for question in questions {
            switch question.status {
            case .correct: correctAnswers += 1
            case .wrong: wrongAnswers += 1
            case .blank: blankAnswers += 1
            }
        }
        return correctAnswers == correct && wrongAnswers == wrong && blankAnswers == blank
    }
}

private extension KeyedDecodingContainer {
    func decodeNumber(forKey key: Key) -> Double? {
        if let value = try? decode(Double.self, forKey: key) { return value }
        if let value = try? decode(String.self, forKey: key) { return Double(value) }
        return nil
    }

    func decodeInteger(forKey key: Key) -> Int? {
        if let value = try? decode(Int.self, forKey: key) { return value }
        if let value = try? decode(String.self, forKey: key) { return Int(value) }
        if let value = try? decode(Double.self, forKey: key) { return Int(value) }
        return nil
    }
}

private extension Dictionary where Key == String, Value == JSONValue {
    func numberValue(_ key: String) -> Double? { self[key]?.numberValue }
    func intValue(_ key: String) -> Int? { self[key]?.numberValue.map(Int.init) }
    func stringValue(_ key: String) -> String? { self[key]?.stringValue }
}

struct ExamsView: View {
    let model: AppModel
    @State private var showingComparison = false
    @State private var addingODS = false

    var body: some View {
        NavigationStack {
            Group {
                if let dashboard = model.examDashboard {
                    #if os(macOS)
                    HSplitView {
                        ScrollView {
                            examsContent(dashboard)
                                .padding(20)
                        }
                        .frame(minWidth: 300, idealWidth: 360, maxWidth: 460)

                        ScrollView {
                            summaryContent(dashboard)
                                .padding(22)
                                .frame(maxWidth: .infinity, alignment: .topLeading)
                        }
                        .frame(minWidth: 420)
                    }
                    #else
                    ScrollView {
                        examsContent(dashboard)
                            .padding(20)
                        Divider()
                        summaryContent(dashboard)
                            .padding(22)
                    }
                    #endif
                } else if let source = model.odsSource {
                    ScrollView { ODSExamList(source: source).padding(20) }
                } else if let error = model.error {
                    ContentUnavailableView("Sınavlar alınamadı", systemImage: "exclamationmark.triangle", description: Text(error))
                } else {
                    ProgressView("Sınavlar yükleniyor...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Deneme Sınavları")
            .toolbar {
                Button { addingODS = true } label: {
                    Label("Akbim ODS’den sınav ekle", systemImage: "plus")
                }
                Button { showingComparison = true } label: {
                    Label("Denemeleri Karşılaştır", systemImage: "checklist.checked")
                }
                .disabled(model.examDashboard?.exams.isEmpty != false)
            }
            .sheet(isPresented: $addingODS) {
                ODSSetupView { model.odsSource = $0 }
            }
            .popover(isPresented: $showingComparison, arrowEdge: .bottom) {
                if let exams = model.examDashboard?.exams {
                    ExamComparisonPopover(
                        exams: exams,
                        model: model,
                        isPresented: $showingComparison
                    )
                }
            }
        }
    }

    @ViewBuilder
    private func examsContent(_ dashboard: ExamDashboard) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if let source = model.odsSource {
                ODSExamList(source: source)
                Divider()
            }
            HStack(alignment: .firstTextBaseline) {
                sectionTitle("Deneme Sınavları")
                Spacer()
                Text("\(dashboard.exams.count) sınav")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if dashboard.exams.isEmpty {
                ContentUnavailableView("Sınav bulunamadı", systemImage: "pencil")
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(dashboard.exams) { exam in
                        NavigationLink {
                            ExamDetailView(exam: exam, model: model)
                        } label: {
                            ExamRow(exam: exam)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func summaryContent(_ dashboard: ExamDashboard) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            sectionTitle("Özet")

            if let kpi = dashboard.kpi {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), alignment: .leading)], alignment: .leading, spacing: 10) {
                    if let count = kpi.examCount { ExamMetricTile(title: "Sınav sayısı", value: "\(count)") }
                    if let value = kpi.avgPoint { ExamMetricTile(title: "Ortalama puan", value: value.formatted(.number.precision(.fractionLength(2)))) }
                    if let value = kpi.lastPoint { ExamMetricTile(title: "Son puan", value: value.formatted(.number.precision(.fractionLength(2)))) }
                    if let value = kpi.lastPointDelta { ExamMetricTile(title: "Son puan değişimi", value: signed(value)) }
                    if let value = kpi.avgSuccess { ExamMetricTile(title: "Ortalama başarı", value: percent(value)) }
                    if let value = kpi.maxPoint { ExamMetricTile(title: "En yüksek puan", value: value.formatted(.number.precision(.fractionLength(2))), detail: kpi.maxPointExamName) }
                    if let lesson = kpi.bestLesson { ExamMetricTile(title: "En yüksek ders", value: percent(lesson.successRate), detail: lesson.lesson) }
                    if let lesson = kpi.worstLesson { ExamMetricTile(title: "En düşük ders", value: percent(lesson.successRate), detail: lesson.lesson) }
                }
            }

            if !dashboard.exams.isEmpty {
                sectionTitle("Puan Grafiği")
                GroupBox {
                    let domain = scoreDomain(for: dashboard)
                    Chart(Array(dashboard.exams.enumerated().reversed()), id: \.element.id) { index, exam in
                        let point = dashboard.normalizedTrendPoints.indices.contains(index)
                            ? dashboard.normalizedTrendPoints[index]
                            : exam.point
                        BarMark(
                            x: .value("Sınav", "\(exam.examDate) · \(dashboard.exams.count - index)"),
                            yStart: .value("Alt sınır", domain.lowerBound),
                            yEnd: .value("Puan", point),
                            width: .ratio(0.68)
                        )
                        .foregroundStyle(.tint)
                        .cornerRadius(4)
                        .annotation(position: .top, spacing: 5) {
                            Text(point.formatted(.number.precision(.fractionLength(0...1))))
                                .font(.caption2.weight(.semibold).monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .chartYAxisLabel("Puan")
                    .chartYScale(domain: domain)
                    .chartYAxis {
                        AxisMarks(position: .leading, values: .stride(by: 50))
                    }
                    .chartPlotStyle { plotArea in
                        plotArea
                            .background(
                                .quaternary.opacity(0.35),
                                in: RoundedRectangle(cornerRadius: 8)
                            )
                    }
                    .frame(height: 270)
                }
            }

            if !dashboard.lessonSuccess.isEmpty {
                sectionTitle("Ders Başarıları")
                Chart(dashboard.lessonSuccess) { lesson in
                    BarMark(
                        x: .value("Başarı", lesson.successRate),
                        y: .value("Ders", lesson.lesson)
                    )
                    .foregroundStyle(.tint)
                }
                .chartXAxisLabel("Başarı (%)")
                .frame(height: max(130, CGFloat(dashboard.lessonSuccess.count) * 32))
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.title3.weight(.semibold))
    }

    private func percent(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(1))))%"
    }

    private func scoreDomain(for dashboard: ExamDashboard) -> ClosedRange<Double> {
        let points = dashboard.normalizedTrendPoints.isEmpty
            ? dashboard.exams.map(\.point)
            : dashboard.normalizedTrendPoints
        let minimumPoint = points.min() ?? 350
        let lowerBound = min(350, floor(minimumPoint / 50) * 50)
        return max(0, lowerBound)...500
    }

    private func signed(_ value: Double) -> String {
        let formatted = value.formatted(.number.precision(.fractionLength(2)))
        return value > 0 ? "+\(formatted)" : formatted
    }
}

// MARK: - Akbim ODS

struct ODSSource {
    let client: ODSClient
    let school: String
    let exams: [ODSClient.Exam]
}

final class ODSClient {
    struct City: Decodable, Identifiable {
        let Plaka: String
        let Ad: String
        var id: String { Plaka }
    }

    struct School: Decodable, Identifiable {
        let KurumKod: String
        let KurumAd: String
        var id: String { KurumKod }
    }

    struct Exam: Decodable, Identifiable {
        let id: Int
        let SinavAd: String
        let Tarih: String
        let DonemAd: String?
        let SinavKod: String?
    }

    struct Result: Decodable {
        struct Lesson: Decodable { let lesson: String }
        struct Score: Decodable { let label: String; let puan: String }
        struct Participation: Decodable { let label: String; let value: Int }
        let lessons: [Lesson]
        let ss, d, y: [Int]
        let n: [Double]
        let p: [Score]
        let nameSurname: String?
        let answer, examKey: [String]?
        let dereceLabel: [String]?
        let derece: [[Int]]?
        let sayi: [Participation]?

        func questions(for index: Int) -> [ExamQuestion] {
            guard let answer, let examKey, answer.indices.contains(index),
                  examKey.indices.contains(index), ss.indices.contains(index) else { return [] }
            let keys = Array(examKey[index].uppercased())
            let responses = Array(answer[index].uppercased())
            guard keys.count == ss[index] else { return [] }
            return keys.indices.map { i in
                let key = String(keys[i])
                let choice = responses.indices.contains(i) ? String(responses[i]) : ""
                let blank = choice.isEmpty || choice == "-" || choice.allSatisfy(\.isWhitespace)
                return ExamQuestion(questionNumber: i + 1, correctAnswer: key,
                                    studentAnswer: blank ? nil : choice,
                                    status: blank ? .blank : (choice == key ? .correct : .wrong))
            }
        }
    }

    private struct Response: Decodable {
        let success: Bool
        let examData: [Exam]?
        let data: Result?
    }

    enum Failure: LocalizedError {
        case address, server, login, unavailable
        var errorDescription: String? {
            switch self {
            case .address: "Geçerli bir HTTPS sunucu adresi girin."
            case .server: "ODS sunucusundan geçerli bir yanıt alınamadı. Adresi kontrol edin."
            case .login: "ODS girişi başarısız. Kurum, sınıf ve öğrenci bilgilerini kontrol edin."
            case .unavailable: "Sonuç alınamadı. Oturum sona erdiyse + ile yeniden bağlanın."
            }
        }
    }

    let server: URL
    private let session = URLSession(configuration: .ephemeral)

    init(address: String) throws {
        let value = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: value.contains("://") ? value : "https://" + value),
              url.scheme == "https", let host = url.host, !host.isEmpty,
              url.user == nil, url.password == nil, url.query == nil, url.fragment == nil,
              url.path.isEmpty || url.path == "/" else { throw Failure.address }
        server = url
    }

    deinit { session.invalidateAndCancel() }

    private func fetch<T: Decodable>(_ path: String, query: [URLQueryItem] = [], body: String? = nil) async throws -> T {
        var request = URLRequest(url: server.appending(path: path).appending(queryItems: query))
        request.timeoutInterval = 20
        if let body {
            request.httpMethod = "POST"
            request.httpBody = Data(body.utf8)
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw Failure.server }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            #if DEBUG
            if case DecodingError.typeMismatch(_, let context) = error {
                print("ODS: Beklenmeyen veri türü:", context.codingPath.map(\.stringValue))
            }
            #endif
            throw Failure.server
        }
    }

    func cities() async throws -> [City] {
        try await fetch("backend/city")
    }

    func schools(city: String) async throws -> [School] {
        try await fetch("backend/city", query: [
            .init(name: "action", value: "loadKurum"), .init(name: "City", value: city)
        ])
    }

    func exams(city: String, school: String, grade: Int, number: String) async throws -> [Exam] {
        var form = URLComponents()
        form.queryItems = [
            .init(name: "logintype", value: "5"), .init(name: "city", value: city),
            .init(name: "kurum", value: school), .init(name: "classLevel", value: String(grade)),
            .init(name: "tcno", value: number)
        ]
        let login: Response = try await fetch("backend/login.php", body: form.percentEncodedQuery)
        guard login.success else { throw Failure.login }
        let index: Response = try await fetch("student/webStuActions.php", query: [.init(name: "action", value: "loadIndex")])
        guard index.success, let exams = index.examData else { throw Failure.unavailable }
        return exams
    }

    func result(for exam: Exam) async throws -> Result {
        let response: Response = try await fetch("student/webStuActions.php", query: [
            .init(name: "action", value: "loadExamResult"), .init(name: "examId", value: String(exam.id))
        ])
        guard response.success, let data = response.data,
              [data.ss.count, data.d.count, data.y.count, data.n.count].allSatisfy({ $0 == data.lessons.count })
        else { throw Failure.unavailable }
        return data
    }
}

private struct ODSSetupView: View {
    let connected: (ODSSource) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("odsServerAddress") private var savedAddress = "okul.ozdebir.net"
    @State private var address = ""
    @State private var client: ODSClient?
    @State private var cities: [ODSClient.City] = []
    @State private var city = ""
    @State private var schools: [ODSClient.School] = []
    @State private var choosingSchool = false
    @State private var school: ODSClient.School?
    @State private var grade = 0
    @State private var number = ""
    @State private var error: String?
    @State private var operation: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            Form {
                Section("ODS sunucusu") {
                    if let client {
                        LabeledContent("Adres", value: client.server.absoluteString)
                        Button("Sunucuyu değiştir") {
                            self.client = nil
                            city = ""
                            resetSchool()
                            number = ""
                        }
                    } else {
                        TextField("okul.ozdebir.net", text: $address)
                            .autocorrectionDisabled()
                        Button("İlleri getir") {
                            run {
                                let ods = try ODSClient(address: address)
                                cities = try await ods.cities()
                                client = ods
                            }
                        }
                    }
                }
                if let client {
                    Section("Kurum") {
                        Picker("İl", selection: $city) {
                            Text("Seçin").tag("")
                            ForEach(cities) { Text($0.Ad).tag($0.id) }
                        }
                        .onChange(of: city) { _, code in
                            resetSchool()
                            guard !code.isEmpty else { return }
                            run {
                                schools = try await client.schools(city: code)
                                if schools.isEmpty {
                                    error = "Bu ilde kurum bulunamadı."
                                } else {
                                    choosingSchool = true
                                }
                            }
                        }
                        if !schools.isEmpty {
                            Button { choosingSchool = true } label: {
                                Label(school?.KurumAd ?? "Kurum ara", systemImage: "magnifyingglass")
                            }
                        }
                    }
                    if let school {
                        Section("Öğrenci") {
                            Picker("Sınıf", selection: $grade) {
                                Text("Seçin").tag(0)
                                ForEach(4...12, id: \.self) { level in
                                    Text(level == 12 ? "12. sınıf / Mezun" : "\(level). sınıf").tag(level)
                                }
                            }
                            SecureField("Öğrenci no veya T.C. kimlik no", text: $number)
                                #if os(iOS)
                                .keyboardType(.numberPad)
                                #endif
                            Button("Sınavları getir") {
                                guard grade != 0 else {
                                    error = "Lütfen sınıfınızı seçin."
                                    return
                                }
                                let studentNumber = number.filter { !$0.isWhitespace }
                                guard !studentNumber.isEmpty else {
                                    error = "Öğrenci numaranızı veya T.C. kimlik numaranızı girin."
                                    return
                                }
                                guard studentNumber.allSatisfy({ $0.isASCII && $0.isNumber }) else {
                                    error = "Numarada yalnızca rakam kullanın."
                                    return
                                }
                                run {
                                    let exams = try await client.exams(city: city, school: school.id, grade: grade, number: studentNumber)
                                    try Task.checkCancellation()
                                    guard !exams.isEmpty else { error = "Bu öğrenci için sınav bulunamadı."; return }
                                    savedAddress = address
                                    connected(ODSSource(client: client, school: school.KurumAd, exams: exams))
                                    dismiss()
                                }
                            }
                        }
                    }
                }
                if operation != nil { ProgressView() }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .formStyle(.grouped)
            .disabled(operation != nil)
            .navigationTitle("Akbim ODS")
            .navigationDestination(isPresented: $choosingSchool) {
                ODSSchoolPicker(schools: schools, selection: $school)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { dismiss() } }
            }
        }
        .onAppear { address = savedAddress }
        .onDisappear { operation?.cancel() }
        #if os(macOS)
        .frame(width: 500, height: 540)
        #endif
    }

    private func resetSchool() {
        schools = []
        choosingSchool = false
        school = nil
        error = nil
    }

    private func run(_ action: @escaping @MainActor () async throws -> Void) {
        error = nil
        operation = Task { @MainActor in
            defer { operation = nil }
            do { try await action() }
            catch { if !Task.isCancelled { self.error = error.localizedDescription } }
        }
    }
}

private struct ODSSchoolPicker: View {
    let schools: [ODSClient.School]
    @Binding var selection: ODSClient.School?
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    var body: some View {
        let terms = search.split(whereSeparator: \.isWhitespace).map(String.init)
        let matches = terms.isEmpty ? schools : schools.filter { school in
            terms.allSatisfy { school.KurumAd.localizedStandardContains($0) }
        }
        List(matches) { school in
            Button {
                selection = school
                dismiss()
            } label: {
                HStack {
                    Text(school.KurumAd)
                    Spacer()
                    if selection?.id == school.id {
                        Image(systemName: "checkmark").foregroundStyle(.tint)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .overlay {
            if matches.isEmpty { ContentUnavailableView.search(text: search) }
        }
        .navigationTitle("Kurum seç")
        #if os(iOS)
        .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: "Okul veya ilçe ara")
        #else
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Okul veya ilçe ara", text: $search)
                    .textFieldStyle(.plain)
                if !search.isEmpty {
                    Button("Aramayı temizle", systemImage: "xmark.circle.fill") { search = "" }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.plain)
                }
            }
            .padding(10)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
            .padding()
        }
        #endif
    }
}

private struct ODSExamList: View {
    let source: ODSSource

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Akbim ODS").font(.headline)
            Text(source.school).font(.caption).foregroundStyle(.secondary)
            ForEach(source.exams) { exam in
                NavigationLink {
                    ODSResultView(client: source.client, exam: exam)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(exam.SinavAd).font(.headline)
                            Text([exam.DonemAd, exam.Tarih].compactMap { $0 }.joined(separator: " · "))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                    .padding(14)
                    .appCardSurface(cornerRadius: 10)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct ODSResultView: View {
    let client: ODSClient
    let exam: ODSClient.Exam
    @State private var result: ODSClient.Result?
    @State private var error: String?
    @State private var attempt = 0

    var body: some View {
        List {
            if let result {
                Section("Sınav bilgileri") {
                    if let name = result.nameSurname { LabeledContent("Öğrenci", value: name) }
                    LabeledContent("Tarih", value: exam.Tarih)
                    if let code = exam.SinavKod { LabeledContent("Sınav kodu", value: code) }
                    LabeledContent("Toplam net", value: result.n.reduce(0, +).formatted(.number.precision(.fractionLength(0...2))))
                }
                ODSRankings(result: result)
                Section("Ders sonuçları") {
                    ForEach(result.lessons.indices, id: \.self) { i in
                        ODSLessonRow(result: result, index: i)
                    }
                }
                if client.server.host == "okul.ozdebir.net" {
                    Section("Video çözümleri ve kazanımlar") {
                        Text("ÖZDEBİR, soru görsellerini ve yanlış cevapların video çözümlerini Akbim ODS mobil uygulamasında sunuyor.")
                            .foregroundStyle(.secondary)
                        Link("Akbim ODS · App Store", destination: URL(string: "https://apps.apple.com/tr/app/akbim-ods/id1602979795")!)
                        Link("Akbim ODS · Google Play", destination: URL(string: "https://play.google.com/store/apps/details?id=com.akbim.akbimods")!)
                    }
                }
            } else if let error {
                Text(error)
                Button("Tekrar dene") { attempt += 1 }
            } else {
                ProgressView("Sonuçlar yükleniyor…")
            }
        }
        .navigationTitle(exam.SinavAd)
        .task(id: attempt) {
            guard result == nil else { return }
            error = nil
            do { result = try await client.result(for: exam) }
            catch { if !Task.isCancelled { self.error = error.localizedDescription } }
        }
    }
}

private struct ODSRankings: View {
    let result: ODSClient.Result

    var body: some View {
        ForEach(result.p.indices, id: \.self) { i in
            Section("Puan ve sıralama") {
                LabeledContent(result.p[i].label, value: result.p[i].puan).font(.headline)
                if let labels = result.dereceLabel, let ranks = result.derece, ranks.indices.contains(i) {
                    ForEach(0..<min(labels.count, ranks[i].count), id: \.self) { j in
                        LabeledContent(labels[j], value: ranks[i][j].formatted())
                    }
                }
            }
        }
        if let entries = result.sayi, !entries.isEmpty {
            Section("Katılımcı sayıları") {
                ForEach(entries, id: \.label) { entry in
                    LabeledContent(entry.label, value: entry.value.formatted())
                }
            }
        }
    }
}

private struct ODSLessonRow: View {
    let result: ODSClient.Result
    let index: Int

    var body: some View {
        let questions = result.questions(for: index)
        VStack(alignment: .leading, spacing: 6) {
            LabeledContent(result.lessons[index].lesson, value: "\(result.n[index].formatted()) net")
                .font(.headline)
            let blank = result.ss[index] - result.d[index] - result.y[index]
            Text("\(result.ss[index]) soru · \(result.d[index]) doğru · \(result.y[index]) yanlış · \(blank) boş")
                .foregroundStyle(.secondary)
            if !questions.isEmpty {
                DisclosureGroup("Cevap anahtarı") {
                    Grid(horizontalSpacing: 16, verticalSpacing: 8) {
                        GridRow {
                            Text("Soru")
                            Text("Cevabım")
                            Text("Anahtar")
                            Text("Durum")
                        }
                        .font(.caption)
                        ForEach(questions) { question in
                            GridRow {
                                Text(question.questionNumber, format: .number)
                                Text(question.studentAnswer ?? "—")
                                Text(question.correctAnswer ?? "—")
                                switch question.status {
                                case .correct: Image(systemName: "checkmark").foregroundStyle(.green).accessibilityLabel("Doğru")
                                case .wrong: Image(systemName: "xmark").foregroundStyle(.red).accessibilityLabel("Yanlış")
                                case .blank: Text("Boş").foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .monospacedDigit()
                    .padding(.vertical, 8)
                }
            }
        }
        .padding(.vertical, 5)
    }
}

private struct ExamComparisonPopover: View {
    let exams: [StudentExam]
    let model: AppModel
    @Binding var isPresented: Bool
    @State private var selectedIDs: Set<String> = []
    @State private var result: ExamComparisonResult?
    @State private var isLoading = false

    var body: some View {
        Group {
            if let result {
                ExamComparisonResultPopup(
                    result: result,
                    selectedExamCount: selectedIDs.count,
                    onChooseAgain: { self.result = nil },
                    onDismiss: { isPresented = false }
                )
            } else {
                ExamSelectionPopover(
                    exams: exams,
                    selectedIDs: $selectedIDs,
                    isLoading: isLoading,
                    onCompare: { Task { await calculate() } },
                    onDismiss: { isPresented = false }
                )
            }
        }
        .animation(.snappy, value: result != nil)
    }

    @MainActor private func calculate() async {
        isLoading = true
        defer { isLoading = false }
        result = await model.compareExams(exams.filter { selectedIDs.contains($0.id) })
    }
}

private struct ExamSelectionPopover: View {
    let exams: [StudentExam]
    @Binding var selectedIDs: Set<String>
    let isLoading: Bool
    let onCompare: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ExamPickerHeader(selectedCount: selectedIDs.count)

            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(exams) { exam in
                        ExamPickerRow(
                            exam: exam,
                            isSelected: selectedIDs.contains(exam.id)
                        ) {
                            toggle(exam.id)
                        }
                    }
                }
            }
            .frame(maxHeight: 310)

            HStack {
                Button("Vazgeç", action: onDismiss)
                    .buttonStyle(.borderless)

                Spacer()

                Button(action: onCompare) {
                    if isLoading {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Label("Karşılaştır", systemImage: "sparkles")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(selectedIDs.isEmpty || isLoading)
            }
        }
        .padding(16)
        .frame(width: 390)
    }

    private func toggle(_ id: String) {
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
        } else {
            selectedIDs.insert(id)
        }
    }
}

private struct ExamPickerHeader: View {
    let selectedCount: Int

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "folder.badge.gearshape")
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 38, height: 38)
                .background(.tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text("Denemeleri Seç")
                    .font(.headline)
                Text(selectedCount == 0 ? "Karşılaştırmak istediğin denemeleri seç." : "\(selectedCount) deneme seçildi")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct ExamPickerRow: View {
    let exam: StudentExam
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: isSelected ? "folder.fill" : "folder")
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                    .font(.title3)

                VStack(alignment: .leading, spacing: 2) {
                    Text(exam.examName)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                    Text("\(exam.examDate) · \(exam.point.formatted(.number.precision(.fractionLength(0...2)))) puan")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(isSelected ? Color.accentColor.opacity(0.12) : Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityValue(isSelected ? "Seçili" : "Seçili değil")
    }
}

private struct ExamComparisonResultPopup: View {
    let result: ExamComparisonResult
    let selectedExamCount: Int
    let onChooseAgain: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.blue.opacity(0.32), .purple.opacity(0.22), .mint.opacity(0.18)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Karşılaştırma hazır", systemImage: "sparkles")
                            .font(.headline)
                        Text("\(selectedExamCount) denemenin ortalaması")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Kapat")
                }

                HStack(spacing: 10) {
                    ExamComparisonMetric(
                        title: "Puan ortalaman",
                        value: result.studentAverage.formatted(.number.precision(.fractionLength(2)))
                    )
                    ExamComparisonMetric(
                        title: "Genel derece",
                        value: result.generalRankAverage?.formatted(.number.precision(.fractionLength(0...2))) ?? "Bulunamadı",
                        detail: result.rankedExamCount > 0 ? "\(result.rankedExamCount) sınavdan" : nil
                    )
                }

                Button("Yeni Seçim", systemImage: "folder") {
                    onChooseAgain()
                }
                .buttonStyle(.bordered)
            }
            .padding(18)
        }
        .background(.regularMaterial)
        .frame(width: 390)
    }
}

private struct ExamComparisonMetric: View {
    let title: String
    let value: String
    var detail: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold))
                .lineLimit(1)
            if let detail {
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct ExamComparisonResult {
    let studentAverage: Double
    let generalRankAverage: Double?
    let rankedExamCount: Int
}

private struct ExamMetricTile: View {
    let title: String
    let value: String
    var detail: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.title3.weight(.semibold)).lineLimit(1)
            if let detail, !detail.isEmpty {
                Text(detail).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 70, alignment: .leading)
        .padding(10)
        .appCardSurface(cornerRadius: 6)
    }
}

private struct ExamRow: View {
    let exam: StudentExam

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(exam.examName)
                    .font(.headline)
                    .lineLimit(2)
                Spacer()
                Text(exam.point.formatted(.number.precision(.fractionLength(2))))
                    .font(.title3.weight(.semibold).monospacedDigit())
            }

            HStack(spacing: 8) {
                Label(exam.examDate, systemImage: "calendar")
                Spacer()
                Text("\(exam.successRate.formatted(.number.precision(.fractionLength(1))))%")
                    .monospacedDigit()
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            ProgressView(value: min(max(exam.successRate, 0), 100), total: 100)
                .tint(.accentColor)

            HStack(spacing: 0) {
                metric("Net", exam.net.formatted(.number.precision(.fractionLength(0...2))))
                Divider().frame(height: 26)
                metric("Doğru", "\(exam.dogru)")
                Divider().frame(height: 26)
                metric("Yanlış", "\(exam.yanlis)")
                Divider().frame(height: 26)
                metric("Boş", "\(exam.bos)")
            }
        }
        .padding(12)
        .appCardSurface(cornerRadius: 8)
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.semibold).monospacedDigit())
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ExamDetailView: View {
    enum Section: String, CaseIterable, Identifiable {
        case results = "Netler"
        case answers = "Cevaplar"
        case analysis = "Kazanım"

        var id: Self { self }
    }

    let exam: StudentExam
    let model: AppModel
    @State private var section: Section = .results

    var body: some View {
        Group {
            if let report = model.examReport {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(exam.examName)
                            .font(.title2.weight(.semibold))
                        if !exam.examDate.isEmpty {
                            Text(exam.examDate)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Divider()

                    ViewThatFits(in: .horizontal) {
                        expandedDetail(report: report)
                            .frame(minWidth: 1120)

                        compactDetail(report: report)
                    }
                }
            } else if model.isLoadingExamReport {
                ProgressView("Sınav detayları yükleniyor...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = model.examReportError {
                ContentUnavailableView("Sınav detayı alınamadı", systemImage: "exclamationmark.triangle", description: Text(error))
            } else {
                ProgressView("Sınav detayları yükleniyor...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(exam.examName)
        .task(id: exam.id) {
            await model.loadExamReport(examId: exam.examId, examType: exam.examType)
        }
    }

    private func expandedDetail(report: ExamSchoolReport) -> some View {
        HStack(spacing: 0) {
            detailColumn("Sonuçlar", systemImage: "chart.bar.doc.horizontal") {
                ExamResultsSection(exam: exam, report: report)
            }
            .frame(minWidth: 350)

            Divider()

            detailColumn("Cevaplar", systemImage: "checklist") {
                ExamAnswersSection(subjects: report.subjectResults())
            }
            .frame(minWidth: 410)

            Divider()

            detailColumn("Kazanım", systemImage: "list.bullet.clipboard") {
                ExamAnalysisSection(lessons: report.achievementAnalyses())
            }
            .frame(minWidth: 350)
        }
    }

    private func compactDetail(report: ExamSchoolReport) -> some View {
        VStack(spacing: 0) {
            Picker("Sınav bölümü", selection: $section) {
                ForEach(Section.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 420)
            .padding(16)

            Divider()

            ExamDetailSectionContent(
                section: section,
                exam: exam,
                report: report
            )
        }
    }

    private func detailColumn<Content: View>(
        _ title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.bar)
            Divider()
            content()
        }
    }
}

private struct ExamDetailSectionContent: View {
    let section: ExamDetailView.Section
    let exam: StudentExam
    let report: ExamSchoolReport

    var body: some View {
        switch section {
        case .results:
            ExamResultsSection(exam: exam, report: report)
        case .answers:
            ExamAnswersSection(subjects: report.subjectResults())
        case .analysis:
            ExamAnalysisSection(lessons: report.achievementAnalyses())
        }
    }
}

private struct ExamResultsSection: View {
    let exam: StudentExam
    let report: ExamSchoolReport

    private var subjects: [ExamSubjectResult] { report.subjectResults() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 130), alignment: .leading)],
                    alignment: .leading,
                    spacing: 8
                ) {
                    ExamMetricTile(title: "Puan", value: (report.score ?? exam.point).formatted(.number.precision(.fractionLength(0...2))))
                    ExamMetricTile(title: "Net", value: (report.totalNet ?? exam.net).formatted(.number.precision(.fractionLength(0...2))))
                    ExamMetricTile(title: "Doğru", value: "\(report.totalCorrect ?? exam.dogru)")
                    ExamMetricTile(title: "Yanlış", value: "\(report.totalWrong ?? exam.yanlis)")
                    ExamMetricTile(title: "Boş", value: "\(report.totalBlank ?? exam.bos)")
                    ExamMetricTile(title: "Soru sayısı", value: "\(report.totalQuestions ?? exam.questionCount)")
                    if let rank = report.classRank {
                        ExamMetricTile(title: "Sınıf derecesi", value: "\(rank)")
                    }
                    if let rank = report.generalRank {
                        ExamMetricTile(title: "Kurum derece", value: "\(rank)")
                    }
                }

                Text("Netler")
                    .font(.title3.weight(.semibold))
                ScrollView(.horizontal) {
                    Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 7) {
                        GridRow {
                            Text("Ders")
                            Text("S.Say")
                            Text("Doğru")
                            Text("Yanlış")
                            Text("Boş")
                            Text("Net")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                        ForEach(subjects) { subject in
                            GridRow {
                                Text(subject.lesson).frame(minWidth: 150, alignment: .leading)
                                Text("\(subject.questionCount)").monospacedDigit()
                                Text("\(subject.correct)").monospacedDigit().foregroundStyle(.green)
                                Text("\(subject.wrong)").monospacedDigit().foregroundStyle(.red)
                                Text("\(subject.blank)").monospacedDigit().foregroundStyle(.secondary)
                                Text(subject.net.formatted(.number.precision(.fractionLength(0...2))))
                                    .monospacedDigit()
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: 900, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct ExamAnswersSection: View {
    let subjects: [ExamSubjectResult]

    private var subjectsWithAnswers: [ExamSubjectResult] {
        subjects.filter { !$0.questions.isEmpty }
    }

    var body: some View {
        if subjectsWithAnswers.isEmpty {
            ContentUnavailableView(
                "Cevap analizi bulunamadı",
                systemImage: "checklist",
                description: Text("Bu sınav için cevap anahtarı veya öğrenci cevabı paylaşılmamış.")
            )
        } else {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(subjectsWithAnswers) { subject in
                        ExamAnswerSubjectSection(subject: subject)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

private struct ExamAnswerSubjectSection: View {
    let subject: ExamSubjectResult

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(subject.lesson)
                    .font(.headline)
                Spacer()
                HStack(spacing: 8) {
                    Label("\(subject.correct)", systemImage: "checkmark")
                        .foregroundStyle(.green)
                    Label("\(subject.wrong)", systemImage: "xmark")
                        .foregroundStyle(.red)
                    Label("\(subject.blank)", systemImage: "circle")
                        .foregroundStyle(.secondary)
                }
                .font(.caption.monospacedDigit())
            }

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 58, maximum: 72), spacing: 6)],
                alignment: .leading,
                spacing: 6
            ) {
                ForEach(subject.questions) { question in
                    ExamQuestionCell(question: question)
                }
            }

            if subject.answerCountsMatchSummary == false {
                Label("Cevap analizi özet D/Y/B değerleriyle uyuşmuyor.", systemImage: "exclamationmark.circle")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }
        }
    }
}

private struct ExamAnalysisSection: View {
    let lessons: [ExamLessonAnalysis]

    var body: some View {
        if !lessons.isEmpty {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    Text("Kazanım Analizi")
                        .font(.title3.weight(.semibold))
                    ForEach(lessons) { lesson in
                        ExamLessonAnalysisSection(analysis: lesson)
                    }
                }
                .padding(20)
                .frame(maxWidth: 900, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            ContentUnavailableView(
                "Kazanım analizi bulunamadı",
                systemImage: "list.bullet.clipboard",
                description: Text("Bu sınav için kazanım bilgisi paylaşılmamış.")
            )
        }
    }
}

private struct ExamLessonAnalysisSection: View {
    let analysis: ExamLessonAnalysis

    var body: some View {
        GroupBox {
            ScrollView(.horizontal) {
                Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 8) {
                    GridRow {
                        Text("Konu / Kazanım")
                        Text("Soru")
                        Text("Doğru")
                        Text("Yanlış")
                        Text("Başarı")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                    Divider()
                        .gridCellColumns(5)

                    ForEach(analysis.topics) { topic in
                        GridRow {
                            Text(topic.topic)
                                .frame(minWidth: 260, maxWidth: 440, alignment: .leading)
                            analysisValue(topic.questionCount, color: .secondary)
                            analysisValue(topic.correct, color: .green)
                            analysisValue(topic.wrong, color: .red)
                            percentageValue(topic.successRate)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(analysis.lesson)
                    .font(.headline)
                Spacer()
                lessonSummary
            }
        }
    }

    private var lessonSummary: some View {
        HStack(spacing: 10) {
            if let count = analysis.questionCount {
                Text("\(count) soru")
            }
            if let correct = analysis.correct {
                Label("\(correct)", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
            if let wrong = analysis.wrong {
                Label("\(wrong)", systemImage: "xmark.circle.fill")
                    .foregroundStyle(.red)
            }
            if let successRate = analysis.successRate {
                Label(
                    successRate.formatted(.number.precision(.fractionLength(0...1))) + "%",
                    systemImage: "chart.bar.fill"
                )
                .foregroundStyle(.blue)
            }
        }
        .font(.caption.monospacedDigit())
        .labelStyle(.titleAndIcon)
    }

    private func analysisValue(_ value: Int?, color: Color) -> some View {
        Text(value.map(String.init) ?? "—")
            .monospacedDigit()
            .foregroundStyle(color)
            .frame(minWidth: 48, alignment: .leading)
    }

    private func percentageValue(_ value: Double?) -> some View {
        Text(value.map { $0.formatted(.number.precision(.fractionLength(0...1))) + "%" } ?? "—")
            .monospacedDigit()
            .foregroundStyle(.blue)
            .frame(minWidth: 58, alignment: .leading)
    }
}

private struct ExamQuestionCell: View {
    let question: ExamQuestion

    private var statusColor: Color {
        switch question.status {
        case .correct: return .green
        case .wrong: return .red
        case .blank: return .secondary
        }
    }

    private var statusText: String {
        switch question.status {
        case .correct: return "Doğru"
        case .wrong: return "Yanlış"
        case .blank: return "Boş"
        }
    }

    private var statusSymbol: String {
        switch question.status {
        case .correct: return "checkmark"
        case .wrong: return "xmark"
        case .blank: return "circle"
        }
    }

    var body: some View {
        VStack(spacing: 5) {
            Text("\(question.questionNumber).")
                .font(.caption.weight(.medium).monospacedDigit())
                .foregroundStyle(.secondary)
            answerDisplay
                .frame(height: 18)
        }
        .frame(maxWidth: .infinity, minHeight: 48)
        .padding(.vertical, 4)
        .appCardSurface(cornerRadius: 6)
        .help(
            "Cevap Anahtarı: \(question.correctAnswer ?? "—")\n"
                + "Öğrenci Cevabı: \(question.studentAnswer ?? "Boş")\n"
                + "Durum: \(statusText)"
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(question.questionNumber). soru, \(statusText)")
        .accessibilityValue(
            "Cevap anahtarı \(question.correctAnswer ?? "belirtilmemiş"), "
                + "öğrenci cevabı \(question.studentAnswer ?? "boş")"
        )
    }

    @ViewBuilder
    private var answerDisplay: some View {
        switch question.status {
        case .correct:
            Image(systemName: statusSymbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(statusColor)
        case .wrong:
            HStack(spacing: 3) {
                Text(question.studentAnswer ?? "—")
                    .foregroundStyle(.red)
                    .font(.caption2.weight(.medium).monospaced())
                Image(systemName: "arrow.right")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(question.correctAnswer ?? "—")
                    .foregroundStyle(.green)
                    .font(.body.weight(.bold).monospaced())
            }
        case .blank:
            HStack(spacing: 3) {
                Text("—")
                    .foregroundStyle(.secondary)
                    .font(.caption2.weight(.medium).monospaced())
                Image(systemName: "arrow.right")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(question.correctAnswer ?? "—")
                    .foregroundStyle(.green)
                    .font(.body.weight(.bold).monospaced())
            }
        }
    }
}

private struct JSONAnalysisView: View {
    let value: JSONValue
    let title: String

    var body: some View {
        switch value {
        case .object(let fields):
            DisclosureGroup(title) {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(fields.keys.sorted(), id: \.self) { key in
                        JSONAnalysisView(value: fields[key] ?? .null, title: key)
                    }
                }
                .padding(.leading, 10)
            }
        case .array(let values):
            DisclosureGroup(title) {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(values.enumerated()), id: \.offset) { index, child in
                        JSONAnalysisView(value: child, title: "\(index + 1)")
                    }
                }
                .padding(.leading, 10)
            }
        default:
            HStack {
                Text(title)
                Spacer()
                Text(displayValue).foregroundStyle(.secondary)
            }
            .font(.callout)
        }
    }

    private var displayValue: String {
        switch value {
        case .string(let string): return string
        case .number(let number): return number.formatted(.number.precision(.fractionLength(0...2)))
        case .bool(let bool): return bool ? "Evet" : "Hayır"
        case .null: return "—"
        case .object, .array: return ""
        }
    }
}
