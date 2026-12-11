import SwiftUI

struct AddEventSheet: View {
    let initialDate: Date

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var eventStore: EventStore

    @State private var title: String = ""
    @State private var kind: PersonalEventKind = .birthday
    @State private var date: Date
    @State private var catColor: CatBlobColor = .babyPink
    @State private var notifyEnabled: Bool = true
    @State private var reminderTime: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var notes: String = ""

    init(initialDate: Date) {
        self.initialDate = initialDate
        _date = State(initialValue: initialDate)
    }

    var body: some View {
        let lang = settings.language

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                ScrollView {
                    VStack(spacing: 16) {
                        // Live Mascot Preview
                        CatBlobView(
                            catColor: catColor,
                            expression: kind == .birthday ? .excited : .happy,
                            accessory: kind == .birthday ? .partyHat : .pinkBow
                        )
                        .frame(width: 96, height: 96)
                        .padding(.top, 4)

                        // Kind Picker
                        Picker("", selection: $kind) {
                            Text(AppStrings.birthdayKind(lang)).tag(PersonalEventKind.birthday)
                            Text(AppStrings.eventKind(lang)).tag(PersonalEventKind.event)
                        }
                        .pickerStyle(.segmented)
                        .liquidGlassCard(cornerRadius: 18, padding: 10)

                        // Title & Notes
                        VStack(spacing: 12) {
                            TextField(AppStrings.titlePlaceholder(lang), text: $title)
                                .font(.body.weight(.semibold))
                                .padding(12)
                                .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))

                            DatePicker(
                                lang == .fa ? "تاریخ" : "Date",
                                selection: $date,
                                displayedComponents: .date
                            )
                            .environment(\.calendar, JalaliCalendarEngine.persianCalendar)
                            .environment(\.locale, lang.locale)
                        }
                        .liquidGlassCard(cornerRadius: 22, padding: 16)

                        // Cat Color Swatches
                        VStack(alignment: .leading, spacing: 10) {
                            Text(AppStrings.mascotSection(lang))
                                .font(.subheadline.weight(.bold))
                            HStack(spacing: 12) {
                                ForEach(CatBlobColor.allCases) { c in
                                    Circle()
                                        .fill(c.color)
                                        .frame(width: 34, height: 34)
                                        .overlay(
                                            Circle()
                                                .strokeBorder(CatCalPalette.ink, lineWidth: catColor == c ? 3 : 1)
                                        )
                                        .scaleEffect(catColor == c ? 1.12 : 1.0)
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.25)) {
                                                catColor = c
                                            }
                                        }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .liquidGlassCard(cornerRadius: 22, padding: 16)

                        // Notification Reminder
                        VStack(spacing: 10) {
                            Toggle(AppStrings.reminderToggle(lang), isOn: $notifyEnabled)
                                .font(.subheadline.weight(.bold))

                            if notifyEnabled {
                                DatePicker(
                                    lang == .fa ? "ساعت یادآوری" : "Reminder Time",
                                    selection: $reminderTime,
                                    displayedComponents: .hourAndMinute
                                )
                            }
                        }
                        .liquidGlassCard(cornerRadius: 22, padding: 16)
                    }
                    .padding(16)
                }
            }
            .navigationTitle(AppStrings.newEventTitle(lang))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppStrings.cancel(lang)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppStrings.save(lang)) {
                        saveEvent()
                    }
                    .fontWeight(.bold)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func saveEvent() {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        let ev = PersonalEvent(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            kind: kind,
            date: date,
            catColor: catColor,
            notifyEnabled: notifyEnabled,
            reminderHour: comps.hour ?? 9,
            reminderMinute: comps.minute ?? 0,
            notes: notes
        )
        if notifyEnabled {
            NotificationManager.shared.requestAuthorization()
        }
        eventStore.add(ev, lang: settings.language, userName: settings.userName)
        dismiss()
    }
}
