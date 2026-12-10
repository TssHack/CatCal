import Foundation

struct TodoItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var isCompleted: Bool = false
    var tagColor: CatBlobColor = .skyBlue
    var createdAt: Date = Date()
}

struct HabitItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var icon: String
    var color: CatBlobColor
    var completedIsoDates: Set<String> = []

    func isDoneToday(now: Date = Date()) -> Bool {
        completedIsoDates.contains(JalaliCalendarEngine.isoKey(for: now))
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

    private let todosKey = "catcal_todos_v1"
    private let habitsKey = "catcal_habits_v1"

    init() {
        load()
        if habits.isEmpty {
            habits = [
                HabitItem(title: "نوشیدن ۸ لیوان آب / Drink Water", icon: "drop.fill", color: .skyBlue),
                HabitItem(title: "۲۰ دقیقه ورزش / Workout", icon: "figure.run", color: .lime),
                HabitItem(title: "مطالعه روزانه / Reading", icon: "book.fill", color: .lilac)
            ]
            save()
        }
    }

    func addTodo(title: String, color: CatBlobColor) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        todos.insert(TodoItem(title: clean, tagColor: color), at: 0)
        save()
    }

    func toggleTodo(_ item: TodoItem) {
        if let idx = todos.firstIndex(where: { $0.id == item.id }) {
            todos[idx].isCompleted.toggle()
            save()
        }
    }

    func deleteTodo(_ item: TodoItem) {
        todos.removeAll { $0.id == item.id }
        save()
    }

    func addHabit(title: String, icon: String, color: CatBlobColor) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        habits.append(HabitItem(title: clean, icon: icon, color: color))
        save()
    }

    func toggleHabitToday(_ habit: HabitItem) {
        guard let idx = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let key = JalaliCalendarEngine.isoKey(for: Date())
        if habits[idx].completedIsoDates.contains(key) {
            habits[idx].completedIsoDates.remove(key)
        } else {
            habits[idx].completedIsoDates.insert(key)
        }
        save()
    }

    func deleteHabit(_ habit: HabitItem) {
        habits.removeAll { $0.id == habit.id }
        save()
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
