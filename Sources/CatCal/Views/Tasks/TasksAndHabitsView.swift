import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct TasksAndHabitsView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: TaskHabitStore

    private enum PlannerTab: Int, CaseIterable {
        case timeline = 0
        case habits = 1
        case focus = 2
    }

    @State private var activeTab: PlannerTab = .timeline
    @State private var showAddTaskSheet = false
    @State private var newHabitTitle = ""
    @State private var showAddHabit = false

    // Pomodoro Focus Timer State
    @State private var focusSecondsLeft: Int = 25 * 60
    @State private var focusRunning: Bool = false
    private let focusTicker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let lang = settings.language
        let totalTodos = max(1, store.todos.count)
        let doneTodos = store.completedTodosCount
        let progress = store.todos.isEmpty ? 0.0 : Double(doneTodos) / Double(totalTodos)

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // 1. Live Progress Ring + CatBlob Coach Card
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .stroke(Color.primary.opacity(0.08), lineWidth: 8)
                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .animation(.spring(response: 0.45), value: progress)

                            Text("\(AppStrings.formatNumber(Int(round(progress * 100)), lang: lang))%")
                                .font(.caption.weight(.black))
                                .contentTransition(.numericText())
                        }
                        .frame(width: 58, height: 58)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(lang == .fa ? "تایم‌لاین و عادت‌های امروز" : "Today's Timeline & Habits")
                                .font(.headline.weight(.black))
                            Text(
                                lang == .fa
                                    ? "کارها: \(AppStrings.formatNumber(doneTodos, lang: .fa))/\(AppStrings.formatNumber(store.todos.count, lang: .fa))  •  عادت‌ها: \(AppStrings.formatNumber(store.completedHabitsTodayCount, lang: .fa))/\(AppStrings.formatNumber(store.habits.count, lang: .fa))"
                                    : "Tasks: \(doneTodos)/\(store.todos.count)  •  Habits: \(store.completedHabitsTodayCount)/\(store.habits.count)"
                            )
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        }

                        Spacer()

                        CatBlobView(
                            catColor: progress >= 1.0 ? .lime : .skyBlue,
                            expression: progress >= 1.0 ? .excited : .happy,
                            accessory: progress >= 1.0 ? .crown : .none
                        )
                        .frame(width: 66, height: 66)
                    }
                    .liquidGlassCard(cornerRadius: 24, padding: 16)

                    // 2. Mode Picker: Timeline / Habits / Focus Timer
                    Picker("", selection: $activeTab) {
                        Text(lang == .fa ? "تایم‌لاین کارها" : "Timeline").tag(PlannerTab.timeline)
                        Text(lang == .fa ? "عادت‌ها (۷ روزه)" : "7-Day Habits").tag(PlannerTab.habits)
                        Text(lang == .fa ? "تمرکز 🍅" : "Focus 🍅").tag(PlannerTab.focus)
                    }
                    .pickerStyle(.segmented)
                    .liquidGlassCard(cornerRadius: 18, padding: 10)

                    // 3. Active Tab Content
                    switch activeTab {
                    case .timeline:
                        timelineSection(lang: lang)
                    case .habits:
                        habitsMatrixSection(lang: lang)
                    case .focus:
                        pomodoroSection(lang: lang)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(lang == .fa ? "کارها و تایم‌لاین" : "Tasks & Timeline")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddTaskSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.subheadline.weight(.bold))
                        .padding(7)
                        .liquidGlassPill()
                }
            }
        }
        .sheet(isPresented: $showAddTaskSheet) {
            AddTimelineTaskSheet()
        }
        .onReceive(focusTicker) { _ in
            guard focusRunning else { return }
            if focusSecondsLeft > 0 {
                focusSecondsLeft -= 1
            } else {
                focusRunning = false
                NotificationManager.shared.sendTestNotification(
                    lang: lang,
                    userName: settings.userName
                )
            }
        }
    }

    // MARK: - Pro Visual Daily Timeline

    @ViewBuilder
    private func timelineSection(lang: AppLanguage) -> some View {
        let items = store.timelineTodos

        VStack(alignment: .leading, spacing: 12) {
            if items.isEmpty {
                VStack(spacing: 12) {
                    CatBlobView(catColor: .lilac, expression: .wink, accessory: .purpleBow, interactive: false)
                        .frame(width: 84, height: 84)
                    Text(lang == .fa ? "تایم‌لاین امروزت خالیه! اولین کار زمان‌بندی‌شده‌ات رو بساز" : "Your timeline is clear! Add your first scheduled task")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button {
                        showAddTaskSheet = true
                    } label: {
                        Label(lang == .fa ? "افزودن کار به تایم‌لاین" : "Add Task to Timeline", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.bold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .liquidGlassPill()
                    }
                }
                .frame(maxWidth: .infinity)
                .liquidGlassCard(cornerRadius: 24, padding: 24)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, todo in
                        HStack(alignment: .top, spacing: 12) {
                            // Left Time Column
                            VStack(spacing: 2) {
                                Text(formattedTime(todo.scheduledDate, lang: lang))
                                    .font(.caption.weight(.black).monospacedDigit())
                                    .foregroundStyle(todo.isCompleted ? .secondary : .primary)
                                Text(lang == .fa ? "\(AppStrings.formatNumber(todo.durationMinutes, lang: .fa)) دق" : "\(todo.durationMinutes)m")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(width: 48)
                            .padding(.top, 12)

                            // Vertical Glowing Timeline Line + Node
                            VStack(spacing: 0) {
                                Rectangle()
                                    .fill(idx == 0 ? Color.clear : Color.primary.opacity(0.15))
                                    .frame(width: 2.5, height: 14)

                                Circle()
                                    .fill(todo.isCompleted ? Color.green : todo.priority.color)
                                    .frame(width: 12, height: 12)
                                    .overlay(Circle().strokeBorder(Color(.systemBackground), lineWidth: 2))

                                Rectangle()
                                    .fill(idx == items.count - 1 ? Color.clear : Color.primary.opacity(0.15))
                                    .frame(width: 2.5)
                                    .frame(minHeight: 46)
                            }

                            // Task Glass Card
                            HStack(spacing: 10) {
                                Button {
                                    #if canImport(UIKit)
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    #endif
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        store.toggleTodo(todo)
                                    }
                                } label: {
                                    Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(todo.isCompleted ? .green : todo.priority.color)
                                }
                                .buttonStyle(.plain)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(todo.title)
                                        .font(.subheadline.weight(.bold))
                                        .strikethrough(todo.isCompleted, color: .secondary)
                                        .foregroundStyle(todo.isCompleted ? .secondary : .primary)

                                    HStack(spacing: 6) {
                                        Label(todo.category.label(lang: lang), systemImage: todo.category.icon)
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(.secondary)

                                        Text(todo.priority.label(lang: lang))
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(todo.priority.color)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(todo.priority.color.opacity(0.14), in: Capsule())

                                        if todo.notifyEnabled {
                                            Image(systemName: "bell.fill")
                                                .font(.caption2)
                                                .foregroundStyle(Color.accentColor)
                                        }
                                    }
                                }

                                Spacer()

                                Button(role: .destructive) {
                                    withAnimation { store.deleteTodo(todo) }
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .liquidGlassCard(cornerRadius: 18, padding: 12)
                            .padding(.bottom, 10)
                        }
                    }
                }
            }
        }
    }

    // MARK: - 7-Day Interactive Habit Matrix

    @ViewBuilder
    private func habitsMatrixSection(lang: AppLanguage) -> some View {
        let last7Days = (0..<7).reversed().compactMap {
            Calendar.current.date(byAdding: .day, value: -$0, to: Date())
        }

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(lang == .fa ? "عادت‌های ۷ روز اخیر" : "7-Day Habit Tracker", systemImage: "flame.fill")
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(.orange)
                Spacer()
                Button {
                    showAddHabit.toggle()
                } label: {
                    Image(systemName: showAddHabit ? "minus" : "plus")
                        .font(.caption.weight(.bold))
                        .padding(7)
                        .liquidGlassPill()
                }
            }

            if showAddHabit {
                HStack(spacing: 8) {
                    TextField(lang == .fa ? "عادت جدید..." : "New habit...", text: $newHabitTitle)
                        .font(.subheadline)
                        .padding(10)
                        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                    Button(lang == .fa ? "افزودن" : "Add") {
                        store.addHabit(title: newHabitTitle, icon: "star.fill", color: .skyBlue)
                        newHabitTitle = ""
                        showAddHabit = false
                    }
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .liquidGlassPill()
                }
            }

            ForEach(store.habits) { habit in
                let streak = habit.currentStreak()
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: habit.icon)
                            .font(.subheadline.weight(.bold))
                            .frame(width: 32, height: 32)
                            .background(habit.color.color.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))

                        Text(habit.title)
                            .font(.subheadline.weight(.bold))

                        Spacer()

                        if streak > 0 {
                            Text(lang == .fa ? "🔥 \(AppStrings.formatNumber(streak, lang: .fa)) روز" : "🔥 \(streak)d")
                                .font(.caption.weight(.heavy))
                                .foregroundStyle(.orange)
                        }
                    }

                    // 7-day interactive dot matrix
                    HStack(spacing: 6) {
                        ForEach(last7Days, id: \.self) { dayDate in
                            let done = habit.isDone(on: dayDate)
                            let jDay = JalaliCalendarEngine.jalaliComponents(from: dayDate).day
                            Button {
                                #if canImport(UIKit)
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                #endif
                                withAnimation(.spring(response: 0.25)) {
                                    store.toggleHabit(habit, on: dayDate)
                                }
                            } label: {
                                VStack(spacing: 3) {
                                    Text(AppStrings.formatNumber(jDay, lang: lang))
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(.secondary)
                                    Circle()
                                        .fill(done ? Color.green : Color.primary.opacity(0.08))
                                        .frame(width: 26, height: 26)
                                        .overlay {
                                            if done {
                                                Image(systemName: "checkmark")
                                                    .font(.caption2.weight(.black))
                                                    .foregroundStyle(.white)
                                            }
                                        }
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .liquidGlassCard(cornerRadius: 20, padding: 14)
            }
        }
    }

    // MARK: - Pomodoro Focus Timer

    @ViewBuilder
    private func pomodoroSection(lang: AppLanguage) -> some View {
        let mins = focusSecondsLeft / 60
        let secs = focusSecondsLeft % 60
        let progress = 1.0 - (Double(focusSecondsLeft) / Double(25 * 60))

        VStack(spacing: 18) {
            CatBlobView(
                catColor: .skyBlue,
                expression: focusRunning ? .neutral : .happy,
                accessory: .none
            )
            .frame(width: 86, height: 86)

            ZStack {
                Circle()
                    .stroke(Color.primary.opacity(0.08), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: max(0.02, progress))
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.3), value: progress)

                Text(AppStrings.formatDigits(String(format: "%02d:%02d", mins, secs), lang: lang))
                    .font(.system(size: 38, weight: .black, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText())
            }
            .frame(width: 180, height: 180)

            HStack(spacing: 12) {
                Button {
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    #endif
                    focusRunning.toggle()
                } label: {
                    Label(
                        focusRunning ? (lang == .fa ? "توقف" : "Pause") : (lang == .fa ? "شروع تمرکز" : "Start Focus"),
                        systemImage: focusRunning ? "pause.fill" : "play.fill"
                    )
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .liquidGlassPill()
                }

                Button {
                    focusRunning = false
                    focusSecondsLeft = 25 * 60
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.subheadline.weight(.bold))
                        .padding(12)
                        .liquidGlassPill()
                }
            }
        }
        .frame(maxWidth: .infinity)
        .liquidGlassCard(cornerRadius: 26, padding: 22)
    }

    private func formattedTime(_ date: Date?, lang: AppLanguage) -> String {
        guard let date else { return lang == .fa ? "امروز" : "Any" }
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        return AppStrings.formatDigits(df.string(from: date), lang: lang)
    }
}

private struct AddTimelineTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: TaskHabitStore

    @State private var title = ""
    @State private var priority: TaskPriority = .medium
    @State private var category: TaskCategory = .personal
    @State private var hasTime = true
    @State private var scheduledDate = Date().addingTimeInterval(3600)
    @State private var duration = 30
    @State private var notify = true

    var body: some View {
        let lang = settings.language
        NavigationStack {
            ZStack {
                PastelGlassBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        TextField(lang == .fa ? "عنوان کار (مثلاً: ارسال گزارش پروژه)" : "Task title...", text: $title)
                            .font(.body.weight(.semibold))
                            .padding(12)
                            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                            .liquidGlassCard(cornerRadius: 20, padding: 14)

                        VStack(alignment: .leading, spacing: 10) {
                            Text(lang == .fa ? "اولویت" : "Priority")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Picker("", selection: $priority) {
                                ForEach(TaskPriority.allCases) { p in
                                    Text(p.label(lang: lang)).tag(p)
                                }
                            }
                            .pickerStyle(.segmented)

                            Text(lang == .fa ? "دسته‌بندی" : "Category")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Picker("", selection: $category) {
                                ForEach(TaskCategory.allCases) { c in
                                    Text(c.label(lang: lang)).tag(c)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        .liquidGlassCard(cornerRadius: 20, padding: 14)

                        VStack(spacing: 12) {
                            Toggle(lang == .fa ? "زمان‌بندی روی تایم‌لاین" : "Schedule on Timeline", isOn: $hasTime)
                                .font(.subheadline.weight(.bold))

                            if hasTime {
                                DatePicker(
                                    lang == .fa ? "زمان شروع" : "Start Time",
                                    selection: $scheduledDate,
                                    displayedComponents: [.date, .hourAndMinute]
                                )
                                .environment(\.calendar, JalaliCalendarEngine.persianCalendar)
                                .environment(\.locale, lang.locale)

                                Picker(lang == .fa ? "مدت" : "Duration", selection: $duration) {
                                    Text("15m").tag(15)
                                    Text("30m").tag(30)
                                    Text("60m").tag(60)
                                    Text("120m").tag(120)
                                }
                                .pickerStyle(.segmented)

                                Toggle(lang == .fa ? "یادآور نوتیفیکیشن" : "Push Notification Reminder", isOn: $notify)
                                    .font(.subheadline.weight(.bold))
                            }
                        }
                        .liquidGlassCard(cornerRadius: 20, padding: 14)
                    }
                    .padding(16)
                }
            }
            .navigationTitle(lang == .fa ? "کار جدید" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppStrings.cancel(lang)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppStrings.save(lang)) {
                        store.addTodo(
                            title: title,
                            priority: priority,
                            category: category,
                            scheduledDate: hasTime ? scheduledDate : nil,
                            durationMinutes: duration,
                            notify: hasTime && notify,
                            lang: lang,
                            userName: settings.userName
                        )
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
