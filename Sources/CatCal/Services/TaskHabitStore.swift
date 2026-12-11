import Foundation
import SwiftUI

enum TaskPriority: String, CaseIterable, Codable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .low:    return .green
        case .medium: return .orange
        case .high:   return .red
        }
    }

    func label(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.low, .fa):    return "کم"
        case (.medium, .fa): return "معمولی"
        case (.high, .fa):   return "فوری"
        case (.low, .en):    return "Low"
        case (.medium, .en): return "Medium"
        case (.high, .en):   return "High"
        }
    }
}

enum TaskCategory: String, CaseIterable, Codable, Identifiable {
    case personal
    case work
    case study
    case health

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .personal: return "person.fill"
        case .work:     return "briefcase.fill"
        case .study:    return "book.fill"
        case .health:   return "heart.fill"
        }
    }

    func label(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.personal, .fa): return "شخصی"
        case (.work, .fa):     return "کار"
        case (.study, .fa):    return "درس"
        case (.health, .fa):   return "سلامتی"
        case (.personal, .en): return "Personal"
        case (.work, .en):     return "Work"
        case (.study, .en):    return "Study"
        case (.health, .en):   return "Health"
        }
    }
}

struct TodoItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var isCompleted: Bool = false
    var priority: TaskPriority = .medium
    var category: TaskCategory = .personal
    var scheduledDate: Date? = nil
    var durationMinutes: Int = 30
    var notifyEnabled: Bool = false
    var tagColor: CatBlobColor = .skyBlue
    var createdAt: Date = Date()
}

struct HabitItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var icon: String
    var color: CatBlobColor
    var completedIsoDates: Set<String> = []

    func isDone(on date: Date = Date()) -> Bool {
        completedIsoDates.contains(JalaliCalendarEngine.isoKey(for: date))
    }

    func isDoneToday(now: Date = Date()) -> Bool {
        isDone(on: now)
    }

    func currentStreak(now: Date = Date()) -> Int {
        var streak = 0
        let cal = JalaliCalendarEngine.gregorianCalendar
        var checkDate = now
        while completedIsoDates.contains(JalaliCalendarEngine.isoKey(for: checkDate)) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = prev
        }
        return streak
    }
}

@MainActor
final class TaskHabitStore: ObservableObject {
    @Published var todos: [TodoItem] = []
    @Published var habits: [HabitItem] = []

    private let todosKey = "catcal_todos_v2"
    private let habitsKey = "catcal_habits_v1"

    init() {
        load()
        if habits.isEmpty {
            habits = [
                HabitItem(title: "نوشیدن ۸ لیوان آب", icon: "drop.fill", color: .skyBlue),
                HabitItem(title: "۲۰ دقیقه ورزش", icon: "figure.run", color: .lime),
                HabitItem(title: "مطالعه روزانه", icon: "book.fill", color: .lilac)
            ]
            save()
        }
    }

    func addTodo(
        title: String,
        priority: TaskPriority,
        category: TaskCategory,
        scheduledDate: Date?,
        durationMinutes: Int,
        notify: Bool,
        lang: AppLanguage,
        userName: String
    ) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        let item = TodoItem(
            title: clean,
            priority: priority,
            category: category,
            scheduledDate: scheduledDate,
            durationMinutes: durationMinutes,
            notifyEnabled: notify
        )
        todos.insert(item, at: 0)
        save()

        if notify, let sched = scheduledDate {
            NotificationManager.shared.requestAuthorization { granted in
                if granted {
                    NotificationManager.shared.scheduleTaskReminder(
                        id: item.id,
                        title: item.title,
                        scheduledDate: sched,
                        lang: lang,
                        userName: userName
                    )
                }
            }
        }
    }

    func toggleTodo(_ item: TodoItem) {
        if let idx = todos.firstIndex(where: { $0.id == item.id }) {
            todos[idx].isCompleted.toggle()
            save()
        }
    }

    func deleteTodo(_ item: TodoItem) {
        todos.removeAll { $0.id == item.id }
        NotificationManager.shared.cancel(eventId: item.id)
        save()
    }

    func addHabit(title: String, icon: String, color: CatBlobColor) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        habits.append(HabitItem(title: clean, icon: icon, color: color))
        save()
    }

    func toggleHabit(_ habit: HabitItem, on date: Date = Date()) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let key = JalaliCalendarEngine.isoKey(for: date)
        if habits[idx].completedIsoDates.contains(key) {
            habits[idx].completedIsoDates.remove(key)
        } else {
            habits[idx].completedIsoDates.insert(key)
        }
        save()
    }

    func toggleHabitToday(_ habit: HabitItem) {
        toggleHabit(habit, on: Date())
    }

    func deleteHabit(_ habit: HabitItem) {
        habits.removeAll { $0.id == habit.id }
        save()
    }

    var timelineTodos: [TodoItem] {
        todos.sorted { a, b in
            if a.isCompleted != b.isCompleted { return !a.isCompleted }
            if let da = a.scheduledDate, let db = b.scheduledDate { return da < db }
            if a.scheduledDate != nil { return true }
            if b.scheduledDate != nil { return false }
            return a.createdAt > b.createdAt
        }
    }

    var completedTodosCount: Int {
        todos.filter(\.isCompleted).count
    }

    var completedHabitsTodayCount: Int {
        habits.filter { $0.isDoneToday() }.count
    }

    private func save() {
        if let td = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(td, forKey: todosKey)
        }
        if let hb = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(hb, forKey: habitsKey)
        }
    }

    private func load() {
        if let td = UserDefaults.standard.data(forKey: todosKey),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: td) {
            todos = decoded
        }
        if let hb = UserDefaults.standard.data(forKey: habitsKey),
           let decoded = try? JSONDecoder().decode([HabitItem].self, from: hb) {
            habits = decoded
        }
    }
}
