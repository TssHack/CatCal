import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct TasksAndHabitsView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: TaskHabitStore

    @State private var newTodoTitle: String = ""
    @State private var newTodoColor: CatBlobColor = .skyBlue
    @State private var newHabitTitle: String = ""
    @State private var showAddHabit: Bool = false

    var body: some View {
        let lang = settings.language
        let totalHabits = max(1, store.habits.count)
        let doneHabits = store.completedHabitsTodayCount
        let allHabitsDone = !store.habits.isEmpty && doneHabits == store.habits.count

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // CatBlob Coach Progress Card
                    HStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(
                                allHabitsDone
                                    ? (lang == .fa ? "عالی بود! همه عادت‌های امروزت تیک خورد 🎉" : "all habits done today! proud of u 🎉")
                                    : (lang == .fa ? "برنامه امروز و عادت‌ها" : "Today's Tasks & Habits")
                            )
                            .font(.headline.weight(.black))

                            Text(
                                lang == .fa
                                    ? "\(AppStrings.formatNumber(doneHabits, lang: .fa)) از \(AppStrings.formatNumber(store.habits.count, lang: .fa)) عادت امروز انجام شده"
                                    : "\(doneHabits) of \(store.habits.count) habits completed today"
                            )
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                            ProgressView(value: Double(doneHabits), total: Double(totalHabits))
                                .tint(allHabitsDone ? .green : CatCalPalette.accentBlue)
                                .padding(.top, 4)
                        }

                        Spacer()

                        CatBlobView(
                            catColor: allHabitsDone ? .lime : .babyPink,
                            expression: allHabitsDone ? .excited : .happy,
                            accessory: allHabitsDone ? .crown : .pinkBow
                        )
                        .frame(width: 76, height: 76)
                    }
                    .liquidGlassCard(tint: allHabitsDone ? CatCalPalette.lime : CatCalPalette.babyPink, cornerRadius: 24, padding: 16)

                    // Habit Tracker Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label(lang == .fa ? "عادت‌های روزانه" : "Daily Habits", systemImage: "flame.fill")
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(.orange)
                            Spacer()
                            Button {
                                showAddHabit.toggle()
                            } label: {
                                Image(systemName: showAddHabit ? "minus" : "plus")
                                    .font(.caption.weight(.bold))
                                    .padding(7)
                                    .liquidGlassPill(tint: CatCalPalette.lime)
                            }
                        }

                        if showAddHabit {
                            HStack(spacing: 8) {
                                TextField(lang == .fa ? "عادت جدید (مثلاً: زبان خواندن)" : "New habit...", text: $newHabitTitle)
                                    .font(.subheadline)
                                    .padding(10)
                                    .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))

                                Button(lang == .fa ? "افزودن" : "Add") {
                                    store.addHabit(title: newHabitTitle, icon: "star.fill", color: .lilac)
                                    newHabitTitle = ""
                                    showAddHabit = false
                                }
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .liquidGlassPill(tint: CatCalPalette.lime)
                            }
                        }

                        ForEach(store.habits) { habit in
                            let done = habit.isDoneToday()
                            let streak = habit.currentStreak()

                            HStack(spacing: 12) {
                                Button {
                                    #if canImport(UIKit)
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    #endif
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
                                        store.toggleHabitToday(habit)
                                    }
                                } label: {
                                    Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                        .font(.title2)
                                        .foregroundStyle(done ? .green : .secondary)
                                }
                                .buttonStyle(.plain)

                                Image(systemName: habit.icon)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(CatCalPalette.ink)
                                    .frame(width: 34, height: 34)
                                    .background(habit.color.color.opacity(0.7), in: RoundedRectangle(cornerRadius: 10))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(habit.title)
                                        .font(.subheadline.weight(.bold))
                                        .strikethrough(done, color: .secondary)
                                    if streak > 0 {
                                        Text(lang == .fa ? "🔥 \(AppStrings.formatNumber(streak, lang: .fa)) روز پیاپی" : "🔥 \(streak) day streak")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(.orange)
                                    }
                                }

                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .liquidGlassCard(cornerRadius: 24, padding: 16)

                    // To-Do List Section
                    VStack(alignment: .leading, spacing: 12) {
                        Label(lang == .fa ? "لیست کارهای امروز (To-Do)" : "To-Do List", systemImage: "checklist")
                            .font(.subheadline.weight(.black))

                        HStack(spacing: 8) {
                            TextField(lang == .fa ? "کار جدید بنویس..." : "Add a new task...", text: $newTodoTitle)
                                .font(.subheadline)
                                .padding(10)
                                .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                                .onSubmit { addTodoAction() }

                            Button {
                                addTodoAction()
                            } label: {
                                Image(systemName: "plus")
                                    .font(.subheadline.weight(.bold))
                                    .padding(10)
                                    .liquidGlassPill(tint: CatCalPalette.skyBlue)
                            }
                        }

                        if store.todos.isEmpty {
                            Text(lang == .fa ? "هنوز کاری ثبت نشده — یه کار کوچیک اضافه کن :3" : "no tasks yet — add one above :3")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, 6)
                        } else {
                            ForEach(store.todos) { todo in
                                HStack(spacing: 10) {
                                    Button {
                                        #if canImport(UIKit)
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        #endif
                                        withAnimation(.spring(response: 0.25)) {
                                            store.toggleTodo(todo)
                                        }
                                    } label: {
                                        Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .font(.title3)
                                            .foregroundStyle(todo.isCompleted ? CatCalPalette.accentBlue : .secondary)
                                    }
                                    .buttonStyle(.plain)

                                    Text(todo.title)
                                        .font(.subheadline.weight(.semibold))
                                        .strikethrough(todo.isCompleted, color: .secondary)
                                        .foregroundStyle(todo.isCompleted ? .secondary : .primary)

                                    Spacer()

                                    Button(role: .destructive) {
                                        withAnimation { store.deleteTodo(todo) }
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 3)
                            }
                        }
                    }
                    .liquidGlassCard(cornerRadius: 24, padding: 16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 98)
            }
        }
        .navigationTitle(lang == .fa ? "کارها و عادت‌ساز" : "Tasks & Habits")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func addTodoAction() {
        guard !newTodoTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        withAnimation(.spring(response: 0.28)) {
            store.addTodo(title: newTodoTitle, color: newTodoColor)
            newTodoTitle = ""
        }
    }
}
