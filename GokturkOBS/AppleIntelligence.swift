import SwiftUI
import Foundation
import AppIntents
#if canImport(FoundationModels)
import FoundationModels
#endif

/// A validated meal representation. Every displayed food name is copied from the OBS source.
struct MealDay: Identifiable, Equatable {
    let date: String
    let soup: String?
    let mainCourse: String?
    let sideDish: String?
    let dessert: String?
    let additionalItems: [String]
    let isUncertain: Bool

    var id: String { date }

    static func from(menuDay: FoodMenuDay) -> MealDay {
        let items = menuDay.items.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let soup = items.first(where: { normalized($0).contains("corba") })
        let remaining = items.filter { $0 != soup }
        let dessertKeywords = ["tatli", "meyve", "sutlac", "puding", "muhallebi", "baklava", "kadayif"]
        let dessert = remaining.first { item in
            let value = normalized(item)
            return dessertKeywords.contains(where: value.contains)
        }
        let withoutDessert = remaining.filter { $0 != dessert }

        return MealDay(
            date: menuDay.heading,
            soup: soup,
            mainCourse: withoutDessert.first,
            sideDish: withoutDessert.dropFirst().first,
            dessert: dessert,
            additionalItems: Array(withoutDessert.dropFirst(2)),
            isUncertain: items.isEmpty || (soup == nil && items.count > 1)
        )
    }

    private static func normalized(_ value: String) -> String {
        normalizedTurkishText(value)
    }
}

/// On-device analysis of a single cafeteria day. Dish names always come from the
/// OBS source; only the interpretation (category, calories, tags) is generated.
struct FoodMenuAnalysisItem: Identifiable, Equatable, Codable, Sendable {
    let name: String
    let category: MealCategory
    let calories: Int?
    let allergens: [String]
    let dietaryTags: [DietaryTag]

    var id: String { name }
}

struct FoodMenuAnalysisDay: Equatable, Codable, Sendable {
    let summary: String
    let items: [FoodMenuAnalysisItem]
    let usedAppleIntelligence: Bool

    func item(named name: String) -> FoodMenuAnalysisItem? {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if let exact = items.first(where: { $0.name == trimmedName }) {
            return exact
        }
        let normalizedName = normalizedTurkishText(trimmedName)
        return items.first {
            normalizedTurkishText($0.name.trimmingCharacters(in: .whitespacesAndNewlines))
                == normalizedName
        }
    }
}

private nonisolated func normalizedTurkishText(_ value: String) -> String {
    value
        .lowercased(with: Locale(identifier: "tr_TR"))
        .replacingOccurrences(of: "ı", with: "i")
        .replacingOccurrences(of: "ş", with: "s")
        .replacingOccurrences(of: "ğ", with: "g")
        .replacingOccurrences(of: "ü", with: "u")
        .replacingOccurrences(of: "ö", with: "o")
        .replacingOccurrences(of: "ç", with: "c")
        .folding(options: .diacriticInsensitive, locale: Locale(identifier: "en_US_POSIX"))
}

@available(macOS 26.0, *)
@Generable(description: "A classification of an OBS meal day. Use only exact dish names supplied in the input.")
private struct GeneratedMealDay {
    let soup: String?
    let mainCourse: String?
    let sideDish: String?
    let dessert: String?
    let additionalItems: [String]
}

@available(macOS 26.0, *)
@Generable(description: "A complete school cafeteria menu copied from the source document.")
private struct GeneratedMenuDocument {
    let days: [GeneratedMenuDocumentDay]
}

@available(macOS 26.0, *)
@Generable(description: "One dated or weekday-labelled day in a school cafeteria menu.")
private struct GeneratedMenuDocumentDay {
    @Guide(description: "Copy the day heading exactly as it appears in the source document.")
    let heading: String

    @Guide(description: "Copy each food name exactly as it appears in the source document. Do not add, combine, translate, or rename foods.")
    let items: [String]
}

@available(macOS 26.0, *)
@Generable(description: "A nutritional analysis of one school cafeteria menu day. Only analyse dishes that are supplied in the input.")
private struct GeneratedFoodMenuAnalysis {
    @Guide(description: "One or two concise Turkish sentences summarising the day's menu and its balance. Never mention a dish that is not supplied.")
    let summary: String

    @Guide(description: "One entry for every supplied dish, in the same order.")
    let items: [GeneratedFoodMenuAnalysisItem]
}

@available(macOS 26.0, *)
@Generable(description: "An analysed dish from a school cafeteria menu.")
private struct GeneratedFoodMenuAnalysisItem {
    @Guide(description: "The dish name copied exactly from the supplied list. Do not rename or translate it.")
    let name: String

    @Guide(description: "One of: soup, mainDish, sideDish, dessertOrFruit, beverage, breadOrOther, snack")
    let category: String

    @Guide(description: "A conservative calorie estimate for one student portion. Use 0 when it cannot be estimated.")
    let calories: Int

    @Guide(description: "Likely allergens using Turkish labels such as Gluten, Süt / Laktoz, Yumurta, Kuruyemiş, Balık. Use an empty list when none are likely.")
    let allergens: [String]

    @Guide(description: "Applicable tags from: vegetarian, vegan, glutenFree, dairyFree, highProtein, halal")
    let dietaryTags: [String]
}

/// Runs only Apple's on-device system model; no network model or synthetic fallback is used.
enum AppleIntelligenceService {
    private static let cachedFactsKey = "appleIntelligence.cachedOBSFacts"

    static func cachedAnswer(for question: String) -> String {
        let facts = UserDefaults.standard.stringArray(forKey: cachedFactsKey) ?? []
        guard !facts.isEmpty else {
            return String(localized: "Open GöktürkOBS and load your latest OBS data first.")
        }
        let normalized = question.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "tr_TR"))
        let prefixes: [String]
        if ["yemek", "tatli", "tavuk", "food", "meal", "lunch"].contains(where: normalized.contains) {
            prefixes = ["Yemek:"]
        } else if ["ders", "program", "class", "schedule", "lesson"].contains(where: normalized.contains) {
            prefixes = []
        } else if normalized.contains("odev") || normalized.contains("homework") || normalized.contains("assignment") {
            prefixes = ["Ödev:"]
        } else if normalized.contains("duyuru") || normalized.contains("announcement") {
            prefixes = ["Duyuru:"]
        } else {
            return String(localized: "I can only answer questions using OBS data loaded in GöktürkOBS.")
        }
        let answer = facts.filter { fact in
            prefixes.isEmpty || prefixes.contains { prefix in fact.hasPrefix(prefix) }
        }
        return answer.isEmpty
            ? String(localized: "No loaded OBS data was found for this topic.")
            : answer.joined(separator: " · ")
    }

    static func availabilityMessage() -> String? {
        #if canImport(FoundationModels)
        guard #available(macOS 26.0, *) else {
            return "Apple Intelligence bu macOS sürümünde kullanılamıyor."
        }
        let model = SystemLanguageModel.default
        guard model.isAvailable else {
            return "Apple Intelligence modeli bu Mac'te henüz kullanıma hazır değil."
        }
        guard model.supportsLocale(Locale(identifier: "tr_TR")) else {
            return "Apple Intelligence şu anda Türkçe için kullanılamıyor."
        }
        return nil
        #else
        return "Apple Intelligence bu uygulama derlemesinde kullanılamıyor."
        #endif
    }

    /// Provides a structured, validated extension point for the existing PDF-based menu extractor.
    static func understandMealDay(_ menuDay: FoodMenuDay) async throws -> MealDay {
        let deterministic = MealDay.from(menuDay: menuDay)
        #if canImport(FoundationModels)
        guard #available(macOS 26.0, *), availabilityMessage() == nil else { return deterministic }
        let sourceItems = menuDay.items.filter { !$0.isEmpty }
        let session = LanguageModelSession(
            model: .default,
            instructions: "The person's locale is tr_TR. Classify Turkish school meals. You MUST only select exact dish names from the supplied list. Do not create or rename food items."
        )
        let itemLines = sourceItems.map { "- " + $0 }.joined(separator: "\n")
        let response = try await session.respond(
            to: "Başlık: \(menuDay.heading)\nYemekler:\n\(itemLines)",
            generating: GeneratedMealDay.self
        )
        let generated = response.content
        let allGenerated = [generated.soup, generated.mainCourse, generated.sideDish, generated.dessert]
            .compactMap { $0 } + generated.additionalItems
        guard allGenerated.allSatisfy(sourceItems.contains) else { return deterministic }

        return MealDay(
            date: menuDay.heading,
            soup: generated.soup,
            mainCourse: generated.mainCourse,
            sideDish: generated.sideDish,
            dessert: generated.dessert,
            additionalItems: generated.additionalItems,
            isUncertain: deterministic.isUncertain
        )
        #else
        return deterministic
        #endif
    }

    /// Interprets a parsed menu day with Apple Intelligence. The model only supplies
    /// category, calorie, allergen and dietary information; every dish name is taken
    /// from the OBS source so the UI can never show an invented food.
    static func analyzeMenuDay(_ menuDay: FoodMenuDay) async throws -> FoodMenuAnalysisDay {
        let sourceItems = menuDay.items
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let fallback = heuristicAnalysis(for: menuDay)
        guard !sourceItems.isEmpty else { return fallback }

        #if canImport(FoundationModels)
        guard #available(macOS 26.0, *), availabilityMessage() == nil else {
            return fallback
        }

        let session = LanguageModelSession(
            model: .default,
            instructions: "The person's locale is tr_TR. You analyse Turkish school cafeteria menus. Analyse only the exact dish names supplied. Never add, remove, rename, translate or combine dishes. Be conservative with calories. Important: dietaryTags and allergens must be consistent - if a dish contains dairy, do NOT tag it dairyFree. If it contains gluten, do NOT tag it glutenFree. If it contains eggs, do NOT tag it vegan. Zeytinyagli dishes are always vegan. Water has no tags. 'Tatlı' should be classified as dessertOrFruit. Always answer in Turkish."
        )
        let response = try await session.respond(
            to: """
            Başlık: \(menuDay.heading)
            Yemekler:
            \(sourceItems.map { "- " + $0 }.joined(separator: "\n"))
            """,
            generating: GeneratedFoodMenuAnalysis.self
        )

        let generated = response.content
        var items: [FoodMenuAnalysisItem] = []
        items.reserveCapacity(sourceItems.count)
        for sourceName in sourceItems {
            guard let generatedItem = generated.items.first(where: {
                sameDish($0.name, sourceName)
            }) else {
                items.append(heuristicItem(for: sourceName))
                continue
            }

            let category = MealCategory(rawValue: generatedItem.category)
                ?? MenuAIParser.inferCategory(for: sourceName)
            let tags = generatedItem.dietaryTags.compactMap(DietaryTag.init(rawValue:))
            items.append(
                FoodMenuAnalysisItem(
                    name: sourceName,
                    category: category,
                    calories: generatedItem.calories > 0 ? generatedItem.calories : nil,
                    allergens: generatedItem.allergens,
                    dietaryTags: tags.isEmpty
                        ? MenuAIParser.inferDietaryTags(for: sourceName)
                        : tags
                )
            )
        }

        return FoodMenuAnalysisDay(
            summary: generated.summary.trimmingCharacters(in: .whitespacesAndNewlines),
            items: items,
            usedAppleIntelligence: true
        )
        #else
        return fallback
        #endif
    }

    /// Offline analysis used when Apple Intelligence is unavailable or still preparing.
    /// It never invents calories; it only classifies the source dish names.
    static func heuristicAnalysis(for menuDay: FoodMenuDay) -> FoodMenuAnalysisDay {
        let items = menuDay.items
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { heuristicItem(for: $0) }

        let groups = MealCategory.allCases.compactMap { category -> String? in
            let count = items.filter { $0.category == category }.count
            guard count > 0 else { return nil }
            return "\(count) \(category.titleTr.lowercased())"
        }
        let summary = groups.isEmpty
            ? ""
            : "Menüde \(groups.joined(separator: ", ")) bulunuyor."

        return FoodMenuAnalysisDay(
            summary: summary,
            items: items,
            usedAppleIntelligence: false
        )
    }

    static func heuristicItem(for name: String) -> FoodMenuAnalysisItem {
        FoodMenuAnalysisItem(
            name: name,
            category: MenuAIParser.inferCategory(for: name),
            calories: nil,
            allergens: MenuAIParser.inferAllergens(for: name),
            dietaryTags: MenuAIParser.inferDietaryTags(for: name)
        )
    }

    private static func sameDish(_ first: String, _ second: String) -> Bool {
        let lhs = normalizedMenuSource(first)
        let rhs = normalizedMenuSource(second)
        guard !lhs.isEmpty, !rhs.isEmpty else { return false }
        if lhs == rhs { return true }
        let shortest = min(lhs.count, rhs.count)
        guard shortest >= 4 else { return false }
        return lhs.contains(rhs) || rhs.contains(lhs)
    }

    /// Parses all extracted menu pages. The model is first asked to return plain JSON,
    /// which is decoded directly and reused via `FoodMenuCacheStore`. Guided
    /// generation remains as a fallback if the model does not follow the JSON format.
    static func parseCompleteMenu(rawText: String) async throws -> [FoodMenuDay] {
        #if canImport(FoundationModels)
        guard #available(macOS 26.0, *) else { throw AppleIntelligenceError.unavailable }
        guard availabilityMessage() == nil else { throw AppleIntelligenceError.unavailable }

        if let jsonDays = try? await parseMenuJSON(rawText: rawText), !jsonDays.isEmpty {
            return verifiedMenu(jsonDays, against: rawText)
        }

        let session = LanguageModelSession(
            model: .default,
            instructions: "The person's locale is tr_TR. You extract Turkish school cafeteria menus. Return only days and dishes explicitly present in the source. Preserve source spelling. Never infer a missing day, date, dish, category, or meal."
        )
        let response = try await session.respond(
            to: "Aşağıdaki metin, yemek listesinin TÜM sayfalarından çıkarılmış ham metindir. Tamamını ayrıştır.\n\n\(rawText)",
            generating: GeneratedMenuDocument.self
        )

        let guidedDays = response.content.days.map { day in
            FoodMenuDay(heading: day.heading, items: day.items, pageIndex: 0)
        }
        return verifiedMenu(guidedDays, against: rawText)
        #else
        throw AppleIntelligenceError.unavailable
        #endif
    }

    #if canImport(FoundationModels)
    private struct RawMenuJSONDocument: Decodable {
        struct Day: Decodable {
            let heading: String
            let items: [String]
        }

        let days: [Day]
    }

    @available(macOS 26.0, *)
    private static func parseMenuJSON(rawText: String) async throws -> [FoodMenuDay] {
        let session = LanguageModelSession(
            model: .default,
            instructions: "The person's locale is tr_TR. You extract Turkish school cafeteria menus. Return only valid JSON and never add commentary. Use only days and dishes explicitly present in the source, and preserve source spelling. Never infer a missing day, date, dish, category, or meal."
        )
        let response = try await session.respond(
            to: """
            Aşağıdaki metin, yemek listesinin TÜM sayfalarından çıkarılmış ham metindir. Yalnızca metinde açıkça bulunan günleri ve yemekleri çıkar.

            SADECE şu biçimde geçerli JSON döndür:
            {"days":[{"heading":"2 Kasım 2026","items":["SÜTLÜ EZME ÇORBASI","ANNE KÖFTE"]}]}

            Metin:
            \(rawText)
            """
        )
        guard let json = jsonObjectString(in: response.content),
              let data = json.data(using: .utf8) else {
            throw AppleIntelligenceError.emptyResponse
        }

        let document = try JSONDecoder().decode(RawMenuJSONDocument.self, from: data)
        return document.days.enumerated().map { index, day in
            FoodMenuDay(heading: day.heading, items: day.items, pageIndex: index)
        }
    }

    private static func jsonObjectString(in text: String) -> String? {
        guard let start = text.firstIndex(of: "{"),
              let end = text.lastIndex(of: "}"),
              start < end else {
            return nil
        }
        return String(text[start...end])
    }
    #endif

    /// Every returned heading and dish must exist in the source before it can be
    /// displayed or cached. This keeps the model from inventing food.
    private static func verifiedMenu(_ days: [FoodMenuDay], against rawText: String) -> [FoodMenuDay] {
        let source = normalizedMenuSource(rawText)
        return days.enumerated().compactMap { index, day in
            let heading = day.heading.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !heading.isEmpty, source.contains(normalizedMenuSource(heading)) else { return nil }
            let items = day.items.filter { item in
                let cleaned = item.trimmingCharacters(in: .whitespacesAndNewlines)
                return !cleaned.isEmpty && source.contains(normalizedMenuSource(cleaned))
            }
            guard !items.isEmpty else { return nil }
            return FoodMenuDay(heading: heading, items: items, pageIndex: index)
        }
    }

    private static func normalizedMenuSource(_ value: String) -> String {
        value
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "tr_TR"))
            .replacingOccurrences(of: #"\\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum AppleIntelligenceError: LocalizedError {
    case unavailable
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .unavailable: String(localized: "Apple Intelligence is currently unavailable.")
        case .emptyResponse: String(localized: "Apple Intelligence returned an empty response.")
        }
    }
}

struct AskGokturkOBSIntent: AppIntent {
    static let title: LocalizedStringResource = "Ask GöktürkOBS"
    static let description = IntentDescription("Answers questions about loaded OBS classes, homework, meals, and announcements.")

    @Parameter(title: "Question")
    var question: String

    static var parameterSummary: some ParameterSummary {
        Summary("Ask GöktürkOBS \(\.$question)")
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let answer = await MainActor.run {
            AppleIntelligenceService.cachedAnswer(for: question)
        }
        return .result(value: answer)
    }
}

struct GokturkOBSShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AskGokturkOBSIntent(),
            phrases: [
                "\(.applicationName) ile GöktürkOBS'a sor",
                "ask \(.applicationName)"
            ],
            shortTitle: "Ask GöktürkOBS",
            systemImageName: "brain.head.profile"
        )
        AppShortcut(
            intent: TomorrowLessonsIntent(),
            phrases: [
                "\(.applicationName) ile yarınki derslerimi söyle",
                "\(.applicationName) yarın hangi derslerim var",
                "\(.applicationName) tell me my classes for tomorrow",
                "what classes do I have tomorrow with \(.applicationName)"
            ],
            shortTitle: "Tomorrow's Classes",
            systemImageName: "calendar"
        )
        AppShortcut(
            intent: ActiveHomeworkIntent(),
            phrases: [
                "\(.applicationName) aktif ödevlerimi söyle",
                "\(.applicationName) ödevlerimi göster",
                "\(.applicationName) tell me my active homework",
                "show my homework with \(.applicationName)"
            ],
            shortTitle: "Active Homework",
            systemImageName: "book.closed"
        )
        AppShortcut(
            intent: NextLessonIntent(),
            phrases: [
                "\(.applicationName) sıradaki dersimi söyle",
                "\(.applicationName) bir sonraki dersim ne",
                "\(.applicationName) tell me my next class",
                "what is my next class with \(.applicationName)"
            ],
            shortTitle: "Next Class",
            systemImageName: "clock"
        )
        AppShortcut(
            intent: GetHomeworkIntent(),
            phrases: ["\(.applicationName) get my homework"],
            shortTitle: "Get Homework",
            systemImageName: "book.closed"
        )
        AppShortcut(
            intent: GetActiveHomeworkIntent(),
            phrases: ["\(.applicationName) get my active homework"],
            shortTitle: "Get Active Homework",
            systemImageName: "checkmark.circle"
        )
    }
}

private enum SiriOBSData {
    @MainActor
    static func loadModel() async -> AppModel {
        let model = AppModel()
        await model.retryWithAutomaticLogin()
        return model
    }

    static func tomorrowLessons(from schedule: LessonSchedule, now: Date = Date()) -> String {
        let calendar = Calendar.current
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) else {
            return String(localized: "Could not determine tomorrow's schedule.")
        }

        let lessons = ScheduleDashboardResolver.lessonsToday(
            in: schedule,
            date: tomorrow,
            calendar: calendar
        )
        guard !lessons.isEmpty else {
            return String(localized: "You have no classes tomorrow.")
        }

        let items = lessons.map { lesson in
            let name = lesson.title.isEmpty ? lesson.subject : lesson.title
            if let time = ScheduleDashboardResolver.timeText(for: lesson, in: schedule) {
                return "\(time) \(name)"
            }
            return name
        }
        let formatted = items.formatted(.list(type: .and))
        return String(localized: "Tomorrow's classes: \(formatted).")
    }

    static func activeHomework(from homework: [Homework]) -> String {
        let active = homework.filter { item in
            guard item.isActive else { return false }
            let status = item.statusName.folding(
                options: [.caseInsensitive, .diacriticInsensitive],
                locale: Locale(identifier: "tr_TR")
            )
            return !status.contains("tamam") && !status.contains("bitti")
        }

        guard !active.isEmpty else {
            return String(localized: "You have no active homework.")
        }

        let items = active.prefix(10).map { item in
            let label = item.lesson.isEmpty
                ? item.title
                : String(localized: "\(item.title) (\(item.lesson))")
            return String(localized: "\(label), due \(item.endDate)")
        }
        let formatted = items.formatted(.list(type: .and))
        let message = String(localized: "Active homework: \(formatted).")
        return active.count > 10
            ? String(localized: "\(message) Showing the first 10 assignments.")
            : message
    }

    static func nextLesson(from schedule: LessonSchedule, now: Date = Date()) -> String {
        guard let upcoming = ScheduleDashboardResolver.upcomingDay(
            in: schedule,
            date: now,
            calendar: .current
        ), let lesson = upcoming.lessons.first else {
            return String(localized: "No upcoming classes found.")
        }

        let name = lesson.title.isEmpty ? lesson.subject : lesson.title
        let day = upcoming.date.formatted(.dateTime.weekday(.wide))
        if let time = ScheduleDashboardResolver.timeText(for: lesson, in: schedule) {
            return String(localized: "Your next class is \(name) on \(day) at \(time).")
        }
        return String(localized: "Your next class is \(name) on \(day).")
    }
}

struct TomorrowLessonsIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Tomorrow's Classes"
    static let description = IntentDescription("Gets tomorrow's classes from GöktürkOBS.")

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let model = await SiriOBSData.loadModel()
        let answer = await MainActor.run {
            guard let schedule = model.schedule else {
                return String(localized: "Schedule unavailable. Sign in to GöktürkOBS.")
            }
            return SiriOBSData.tomorrowLessons(from: schedule)
        }
        return .result(value: answer)
    }
}

struct ActiveHomeworkIntent: AppIntent {
    static let title: LocalizedStringResource = "Tell Me My Active Homework"
    static let description = IntentDescription("Lists active homework in GöktürkOBS.")

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let model = await SiriOBSData.loadModel()
        let answer = await MainActor.run {
            if !model.authenticated || model.homeworkError != nil {
                return String(localized: "Homework unavailable. Sign in to GöktürkOBS.")
            }
            return SiriOBSData.activeHomework(from: model.homework)
        }
        return .result(value: answer)
    }
}

struct NextLessonIntent: AppIntent {
    static let title: LocalizedStringResource = "Get My Next Class"
    static let description = IntentDescription("Gets your next class from GöktürkOBS.")

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let model = await SiriOBSData.loadModel()
        let answer = await MainActor.run {
            guard let schedule = model.schedule else {
                return String(localized: "Schedule unavailable. Sign in to GöktürkOBS.")
            }
            return SiriOBSData.nextLesson(from: schedule)
        }
        return .result(value: answer)
    }
}

struct HomeworkAppEntity: AppEntity, Identifiable {
    let id: String

    @Property(title: "Homework ID")
    var homeworkID: Int

    @Property(title: "Title")
    var title: String

    @Property(title: "Lesson")
    var lesson: String

    @Property(title: "Due Date")
    var dueDate: String

    @Property(title: "Status")
    var status: String

    @Property(title: "Active")
    var isActive: Bool

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Homework")
    static let defaultQuery = HomeworkEntityQuery()

    var displayRepresentation: DisplayRepresentation {
        let subtitle: LocalizedStringResource = lesson.isEmpty
            ? "ID: \(homeworkID)"
            : "\(lesson) · ID: \(homeworkID)"
        return DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(subtitle)"
        )
    }

    init(homework: Homework) {
        id = String(homework.id)
        homeworkID = homework.id
        title = homework.title
        lesson = homework.lesson
        dueDate = homework.endDate
        status = homework.statusName
        isActive = homework.isActive
    }
}

struct HomeworkEntityQuery: EntityQuery {
    func entities(for identifiers: [HomeworkAppEntity.ID]) async throws -> [HomeworkAppEntity] {
        let homework = try await SiriHomeworkSupport.loadHomework()
        let requestedIDs = Set(identifiers)
        return homework
            .filter { requestedIDs.contains(String($0.id)) }
            .map(HomeworkAppEntity.init(homework:))
    }

    func suggestedEntities() async throws -> [HomeworkAppEntity] {
        try await SiriHomeworkSupport.loadHomework()
            .prefix(50)
            .map(HomeworkAppEntity.init(homework:))
    }
}

private enum SiriHomeworkError: Error, CustomLocalizedStringResourceConvertible {
    case unavailable
    case notFound
    case fileNotFound

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .unavailable:
            "Homework unavailable. Sign in to GöktürkOBS first."
        case .notFound:
            "The requested homework was not found."
        case .fileNotFound:
            "The requested file was not found in this homework."
        }
    }
}

@MainActor
private enum SiriHomeworkSupport {
    static func loadModel() async throws -> AppModel {
        let model = AppModel()
        await model.retryWithAutomaticLogin()
        guard model.authenticated, model.homeworkError == nil else {
            throw SiriHomeworkError.unavailable
        }
        return model
    }

    static func loadHomework() async throws -> [Homework] {
        try await loadModel().homework
    }

    static func isActive(_ homework: Homework) -> Bool {
        guard homework.isActive else { return false }
        let status = homework.statusName.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: Locale(identifier: "tr_TR")
        )
        return !status.contains("tamam")
            && !status.contains("bitti")
            && !status.contains("teslim edildi")
    }

    static func details(for homeworkID: Int) async throws -> HomeworkDetail {
        let model = try await loadModel()
        return try await model.client.loadHomeworkDetail(id: homeworkID)
    }

    static func download(fileID: Int, for homeworkID: Int) async throws -> URL {
        let model = try await loadModel()
        let detail = try await model.client.loadHomeworkDetail(id: homeworkID)
        let files = detail.attachFiles + detail.studentAttachFiles + detail.answerFiles
        guard let file = files.first(where: { $0.fileId == fileID }) else {
            throw SiriHomeworkError.fileNotFound
        }
        guard let downloadsDirectory = FileManager.default.urls(
            for: .downloadsDirectory,
            in: .userDomainMask
        ).first else {
            throw SiriHomeworkError.unavailable
        }
        try FileManager.default.createDirectory(
            at: downloadsDirectory,
            withIntermediateDirectories: true
        )

        let name = URL(fileURLWithPath: file.fileName).lastPathComponent
        let safeName = name.isEmpty || name == "/" ? "homework-\(file.fileId)" : name
        let destination = downloadsDirectory.appendingPathComponent(safeName)
        let data = try await model.client.downloadHomeworkFile(file)
        try data.write(to: destination, options: .atomic)
        return destination
    }
}

struct GetHomeworkIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Homework"
    static let description = IntentDescription("Returns homework from GöktürkOBS, including each homework ID.")

    func perform() async throws -> some IntentResult & ReturnsValue<[HomeworkAppEntity]> {
        let homework = try await SiriHomeworkSupport.loadHomework()
        return .result(value: homework.map(HomeworkAppEntity.init(homework:)))
    }
}

struct GetActiveHomeworkIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Active Homework"
    static let description = IntentDescription("Returns active homework from GöktürkOBS, including each homework ID.")

    func perform() async throws -> some IntentResult & ReturnsValue<[HomeworkAppEntity]> {
        let homework = try await SiriHomeworkSupport.loadHomework()
            .filter(SiriHomeworkSupport.isActive)
        return .result(value: homework.map(HomeworkAppEntity.init(homework:)))
    }
}

struct GetHomeworkDetailsIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Homework Details"
    static let description = IntentDescription("Gets the full details of a selected GöktürkOBS homework item.")

    @Parameter(title: "Homework")
    var homework: HomeworkAppEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Get details for \(\.$homework)")
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let detail = try await SiriHomeworkSupport.details(for: Int(homework.id) ?? 0)
        let description = detail.description.trimmingCharacters(in: .whitespacesAndNewlines)
        var lines = [
            String(localized: "ID: \(detail.id)"),
            detail.title,
            String(localized: "Lesson: \(detail.lesson)"),
            String(localized: "Due date: \(detail.endDate)"),
            String(localized: "Status: \(detail.statusName)")
        ]
        if !detail.teaNameSurname.isEmpty {
            lines.append(String(localized: "Teacher: \(detail.teaNameSurname)"))
        }
        if let topic = detail.konuAd, !topic.isEmpty {
            lines.append(String(localized: "Topic: \(topic)"))
        }
        let files = (detail.attachFiles + detail.studentAttachFiles + detail.answerFiles)
            .map { String(localized: "\($0.fileName) (file ID: \($0.fileId))") }
        if !files.isEmpty {
            lines.append(String(localized: "Files: \(files.formatted(.list(type: .and)))"))
        }
        if !description.isEmpty {
            lines.append(description)
        }
        return .result(value: lines.joined(separator: "\n"))
    }
}

struct DownloadHomeworkFileIntent: AppIntent {
    static let title: LocalizedStringResource = "Download Homework File"
    static let description = IntentDescription("Downloads a homework attachment using the homework ID and file ID.")

    @Parameter(title: "Homework")
    var homework: HomeworkAppEntity

    @Parameter(title: "File ID")
    var fileID: Int

    static var parameterSummary: some ParameterSummary {
        Summary("Download file \(\.$fileID) from \(\.$homework)")
    }

    func perform() async throws -> some IntentResult & ReturnsValue<URL> {
        let url = try await SiriHomeworkSupport.download(
            fileID: fileID,
            for: Int(homework.id) ?? 0
        )
        return .result(value: url)
    }
}
