import Foundation
import Combine
@preconcurrency import UserNotifications

/// Yerel bildirim yöneticisi. Ödev, sınav, yemek ve ders hatırlatıcıları planlar.
@MainActor
final class NotificationService: ObservableObject {
    static let shared = NotificationService()

    @Published var isEnabled: Bool = UserDefaults.standard.bool(forKey: "notificationsEnabled") {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "notificationsEnabled")
            if isEnabled {
                Task { await requestPermission() }
            } else {
                cancelAll()
            }
        }
    }

    private init() {}

    // MARK: - Permission

    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            return false
        }
    }

    func checkPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        return settings.authorizationStatus == .authorized
    }

    // MARK: - Homework Reminders

    func scheduleHomeworkReminders(_ homework: [Homework]) {
        let center = UNUserNotificationCenter.current()
        // Eski ödev bildirimlerini temizle
        cancelHomeworkReminders()

        let activeHomework = homework.filter { $0.isActive }
        let calendar = Calendar.current

        for hw in activeHomework.prefix(20) { // iOS limit: 64 pending
            // Teslim tarihinden 1 gün önce 18:00
            if let endDate = parseDate(hw.endDate) {
                let reminderDate = calendar.date(byAdding: .day, value: -1, to: endDate) ?? endDate
                var components = calendar.dateComponents([.year, .month, .day], from: reminderDate)
                components.hour = 18
                components.minute = 0

                let content = UNMutableNotificationContent()
                content.title = "Ödev Hatırlatıcı"
                content.body = "\(hw.title) (\(hw.lesson)) yarın teslim!"
                content.sound = .default
                content.categoryIdentifier = "homework"

                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "homework-\(hw.id)-reminder",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }

            // Teslim günü sabah 08:00
            if let endDate = parseDate(hw.endDate) {
                var components = calendar.dateComponents([.year, .month, .day], from: endDate)
                components.hour = 8
                components.minute = 0

                let content = UNMutableNotificationContent()
                content.title = "Ödev Teslim Günü"
                content.body = "\(hw.title) (\(hw.lesson)) bugün teslim!"
                content.sound = .default
                content.categoryIdentifier = "homework"

                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "homework-\(hw.id)-due",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }

    func cancelHomeworkReminders() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let homeworkIds = requests.filter { $0.identifier.hasPrefix("homework-") }.map { $0.identifier }
            center.removePendingNotificationRequests(withIdentifiers: homeworkIds)
        }
    }

    // MARK: - Exam Reminders

    func scheduleExamReminders(_ exams: [StudentExam]) {
        let center = UNUserNotificationCenter.current()
        cancelExamReminders()

        let calendar = Calendar.current
        for exam in exams.prefix(10) {
            guard let examDate = parseDate(exam.examDate) else { continue }

            // Sınavdan 1 gün önce 19:00
            if let reminderDate = calendar.date(byAdding: .day, value: -1, to: examDate) {
                var components = calendar.dateComponents([.year, .month, .day], from: reminderDate)
                components.hour = 19
                components.minute = 0

                let content = UNMutableNotificationContent()
                content.title = "Sınav Hatırlatıcı"
                content.body = "\(exam.examName) yarın! Hazırlıklarını tamamla."
                content.sound = .default
                content.categoryIdentifier = "exam"

                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "exam-\(exam.examId)-reminder",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }

            // Sınav günü sabah 07:30
            var components = calendar.dateComponents([.year, .month, .day], from: examDate)
            components.hour = 7
            components.minute = 30

            let content = UNMutableNotificationContent()
            content.title = "Sınav Günü"
            content.body = "\(exam.examName) bugün! Başarılar dileriz."
            content.sound = .default
            content.categoryIdentifier = "exam"

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: "exam-\(exam.examId)-day",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }

    func cancelExamReminders() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let examIds = requests.filter { $0.identifier.hasPrefix("exam-") }.map { $0.identifier }
            center.removePendingNotificationRequests(withIdentifiers: examIds)
        }
    }

    // MARK: - Daily Food Reminder

    func scheduleDailyFoodReminder(meal: String) {
        let center = UNUserNotificationCenter.current()
        // Eski yemek bildirimlerini temizle
        center.getPendingNotificationRequests { requests in
            let foodIds = requests.filter { $0.identifier.hasPrefix("food-") }.map { $0.identifier }
            center.removePendingNotificationRequests(withIdentifiers: foodIds)
        }

        var components = DateComponents()
        components.hour = 7
        components.minute = 45

        let content = UNMutableNotificationContent()
        content.title = "Bugünün Yemeği"
        content.body = meal
        content.sound = .default
        content.categoryIdentifier = "food"

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: "food-daily",
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    // MARK: - Daily Class Reminder

    func scheduleDailyClassReminder(lessons: [String]) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let classIds = requests.filter { $0.identifier.hasPrefix("class-") }.map { $0.identifier }
            center.removePendingNotificationRequests(withIdentifiers: classIds)
        }

        guard !lessons.isEmpty else { return }

        var components = DateComponents()
        components.hour = 20
        components.minute = 0

        let content = UNMutableNotificationContent()
        content.title = "Yarının Dersleri"
        content.body = lessons.joined(separator: ", ")
        content.sound = .default
        content.categoryIdentifier = "class"

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: "class-daily",
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    // MARK: - Cancel All

    func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
    }

    // MARK: - Helpers

    private static let dateFormatters: [DateFormatter] = {
        let formats = ["yyyy-MM-dd'T'HH:mm:ss.SSSZ", "yyyy-MM-dd'T'HH:mm:ssZ", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd", "dd.MM.yyyy", "dd/MM/yyyy"]
        return formats.map { format in
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "tr_TR_POSIX")
            formatter.dateFormat = format
            return formatter
        }
    }()

    private func parseDate(_ value: String) -> Date? {
        for formatter in Self.dateFormatters {
            if let date = formatter.date(from: value) {
                return date
            }
        }
        return nil
    }
}