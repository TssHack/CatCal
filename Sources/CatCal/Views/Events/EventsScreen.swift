import SwiftUI

struct EventsScreen: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var eventStore: EventStore
    @State private var showAddSheet = false

    var body: some View {
        let lang = settings.language

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                if eventStore.events.isEmpty {
                    VStack(spacing: 16) {
                        CatBlobView(
                            catColor: .babyPink,
                            expression: .happy,
                            accessory: .partyHat
                        )
                        .frame(width: 130, height: 130)

                        Text(AppStrings.emptyEventsCaption(lang))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.secondary)

                        Button {
                            showAddSheet = true
                        } label: {
                            Label(AppStrings.addFirstEvent(lang), systemImage: "plus.circle.fill")
                                .font(.subheadline.weight(.bold))
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .liquidGlassPill(tint: CatCalPalette.skyBlue)
                        }
                    }
                    .liquidGlassCard(cornerRadius: 28, padding: 28)
                    .padding(.horizontal, 24)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            if !eventStore.upcomingBirthdays.isEmpty {
                                Text(AppStrings.birthdaysSection(lang))
                                    .font(.headline.weight(.black))
                                    .padding(.horizontal, 4)

                                ForEach(eventStore.upcomingBirthdays) { bday in
                                    let days = JalaliCalendarEngine.daysUntilNextBirthday(birthDate: bday.date)
                                    HStack(spacing: 12) {
                                        CatBlobView(
                                            catColor: bday.catColor,
                                            expression: days == 0 ? .excited : .happy,
                                            accessory: .partyHat,
                                            interactive: false
                                        )
                                        .frame(width: 56, height: 56)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(bday.title)
                                                .font(.headline.weight(.bold))
                                            Text(JalaliCalendarEngine.formattedJalaliFull(bday.date, lang: lang))
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        Text(AppStrings.daysLeft(days, lang: lang))
                                            .font(.caption.weight(.heavy))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(CatCalPalette.babyPink.opacity(0.65), in: Capsule())

                                        Button(role: .destructive) {
                                            eventStore.delete(bday)
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .liquidGlassCard(tint: bday.catColor.color, cornerRadius: 22, padding: 14)
                                }
                            }

                            if !eventStore.personalEventsSorted.isEmpty {
                                Text(AppStrings.personalEventsSection(lang))
                                    .font(.headline.weight(.black))
                                    .padding(.horizontal, 4)

                                ForEach(eventStore.personalEventsSorted) { ev in
                                    HStack(spacing: 12) {
                                        CatBlobView(
                                            catColor: ev.catColor,
                                            expression: .neutral,
                                            accessory: .none,
                                            interactive: false
                                        )
                                        .frame(width: 48, height: 48)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(ev.title)
                                                .font(.headline.weight(.bold))
                                            Text(JalaliCalendarEngine.formattedJalaliFull(ev.date, lang: lang))
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        if ev.notifyEnabled {
                                            Image(systemName: "bell.fill")
                                                .font(.caption)
                                                .foregroundStyle(CatCalPalette.accentBlue)
                                        }

                                        Button(role: .destructive) {
                                            eventStore.delete(ev)
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .liquidGlassCard(cornerRadius: 22, padding: 14)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 98)
                    }
                }
            }
            .navigationTitle(AppStrings.eventsTitle(lang))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.body.weight(.bold))
                            .frame(width: 34, height: 34)
                            .liquidGlassPill(tint: CatCalPalette.skyBlue)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddEventSheet(initialDate: Date())
            }
        }
    }
}
