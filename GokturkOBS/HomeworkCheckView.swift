import SwiftUI
import Foundation

/// Ödev kontrol saatlerini girip, o gün hangi kitapları getirmen gerektiğini gösteren görünüm.
struct HomeworkCheckView: View {
    @ObservedObject var model: AppModel

    @State private var checkSchedule: [Int: Set<String>] = [:] // day (1-7) -> set of subject names
    @State private var selectedDay: Int = 1

    private var dayNames: [String] {
        ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"]
    }

    private var subjectsForDay: [String] {
        guard let schedule = model.schedule else { return [] }
        let apiDay = selectedDay
        var seen = Set<String>()
        return schedule.data.data
            .filter { $0.y == apiDay }
            .sorted { $0.x < $1.x }
            .compactMap { lesson in
                let name = lesson.title.isEmpty ? lesson.subject : lesson.title
                guard !name.isEmpty else { return nil }
                // Deduplicate by first two words (e.g., "Din Kültürü")
                let words = name.split(whereSeparator: \.isWhitespace).map(String.init)
                let key = words.prefix(2).joined(separator: " ").lowercased(with: Locale(identifier: "tr_TR"))
                guard !seen.contains(key) else { return nil }
                seen.insert(key)
                return name
            }
    }

    private var checkedSubjects: Set<String> {
        checkSchedule[selectedDay] ?? []
    }

    private var booksToBring: [String] {
        let checked = checkedSubjects
        let subjects = subjectsForDay
        // Ödev kontrolü olan derslerin kitaplarını getir
        return subjects.filter { checked.contains($0) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                HStack {
                    Image(systemName: "book.closed.fill")
                        .font(.title2)
                        .foregroundStyle(.tint)
                    Text("Ödev Kontrol & Kitap")
                        .font(.title2.bold())
                    Spacer()
                }

                // Day selector
                HStack {
                    Text("Gün:")
                        .font(.headline)
                    Picker("Gün", selection: $selectedDay) {
                        ForEach(1...7, id: \.self) { day in
                            Text(dayNames[day - 1]).tag(day)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Lessons for selected day
                GroupBox("Dersler") {
                    if subjectsForDay.isEmpty {
                        Text("Bu gün için ders bulunamadı.")
                            .foregroundStyle(.secondary)
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(subjectsForDay, id: \.self) { subject in
                                Toggle(isOn: Binding(
                                    get: { checkedSubjects.contains(subject) },
                                    set: { isOn in
                                        var set = checkedSubjects
                                        if isOn {
                                            set.insert(subject)
                                        } else {
                                            set.remove(subject)
                                        }
                                        checkSchedule[selectedDay] = set
                                        saveSchedule()
                                    }
                                )) {
                                    HStack {
                                        Image(systemName: "book.fill")
                                            .foregroundStyle(.secondary)
                                        Text(subject)
                                    }
                                }
                                #if os(macOS)
                                .toggleStyle(.checkbox)
                                #else
                                .toggleStyle(.switch)
                                #endif
                            }
                        }
                    }
                }

                // Books to bring
                GroupBox("Getirilecek Kitaplar") {
                    if booksToBring.isEmpty {
                        Text("Ödev kontrolü olan ders yok. Yukarıdan seçin.")
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(booksToBring, id: \.self) { book in
                                HStack {
                                    Image(systemName: "book.fill")
                                        .foregroundStyle(.blue)
                                    Text(book)
                                        .font(.body.weight(.medium))
                                }
                            }
                        }
                    }
                }

                // Homework list for reference
                if !model.homework.isEmpty {
                    GroupBox("Aktif Ödevler") {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(model.homework.filter { $0.isActive }.prefix(5)) { hw in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(hw.title)
                                            .font(.subheadline.weight(.medium))
                                        Text("\(hw.lesson) - \(hw.teaNameSurname)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(hw.endDate)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                if hw.id != model.homework.filter({ $0.isActive }).prefix(5).last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: 700, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .top)
        }
        .navigationTitle("Ödev Kontrol & Kitap")
        .onAppear {
            loadSchedule()
        }
    }

    private func saveSchedule() {
        if let data = try? JSONEncoder().encode(checkSchedule) {
            UserDefaults.standard.set(data, forKey: "homeworkCheckSchedule")
        }
    }

    private func loadSchedule() {
        if let data = UserDefaults.standard.data(forKey: "homeworkCheckSchedule"),
           let decoded = try? JSONDecoder().decode([Int: Set<String>].self, from: data) {
            checkSchedule = decoded
        }
    }
}