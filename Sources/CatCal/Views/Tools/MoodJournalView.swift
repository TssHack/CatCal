import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum DailyMood: String, CaseIterable, Codable, Identifiable {
    case amazing
    case calm
    case tired
    case stressed
    case sad

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .amazing:  return "😄"
        case .calm:     return "🙂"
        case .tired:    return "😴"
        case .stressed: return "😵"
        case .sad:      return "🥺"
        }
    }

    var catColor: CatBlobColor {
        switch self {
        case .amazing:  return .lime
        case .calm:     return .skyBlue
        case .tired:    return .lilac
        case .stressed: return .butterCream
        case .sad:      return .babyPink
        }
    }

    var catExpression: CatBlobExpression {
        switch self {
        case .amazing:  return .excited
        case .calm:     return .happy
        case .tired:    return .sleepy
        case .stressed: return .neutral
        case .sad:      return .sleepy
        }
    }

    func label(lang: AppLanguage) -> String {
        switch (self, lang) {
        case (.amazing, .fa):  return "عالی"
        case (.calm, .fa):     return "آروم"
        case (.tired, .fa):    return "خسته"
        case (.stressed, .fa): return "پراسترس"
        case (.sad, .fa):      return "غمگین"
        case (.amazing, .en):  return "Amazing"
        case (.calm, .en):     return "Calm"
        case (.tired, .en):    return "Tired"
        case (.stressed, .en): return "Stressed"
        case (.sad, .en):      return "Low"
        }
    }
}

struct MoodJournalEntry: Identifiable, Codable, Hashable {
    var id: String // ISO date key YYYY-MM-DD
    var date: Date
    var mood: DailyMood
    var note: String
}

@MainActor
final class MoodJournalStore: ObservableObject {
    @Published var entries: [MoodJournalEntry] = []
    private let key = "catcal_mood_journal_v1"

    init() { load() }

    func entry(for date: Date) -> MoodJournalEntry? {
        let k = JalaliCalendarEngine.isoKey(for: date)
        return entries.first(where: { $0.id == k })
    }

    func saveEntry(date: Date, mood: DailyMood, note: String) {
        let k = JalaliCalendarEngine.isoKey(for: date)
        let clean = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if let idx = entries.firstIndex(where: { $0.id == k }) {
            entries[idx].mood = mood
            entries[idx].note = clean
        } else {
            entries.insert(MoodJournalEntry(id: k, date: date, mood: mood, note: clean), at: 0)
        }
        entries.sort { $0.date > $1.date }
        persist()
    }

    func delete(_ entry: MoodJournalEntry) {
        entries.removeAll { $0.id == entry.id }
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([MoodJournalEntry].self, from: data) else {
            return
        }
        entries = decoded
    }
}

struct MoodJournalView: View {
    @EnvironmentObject private var settings: AppSettings
    @EnvironmentObject private var store: MoodJournalStore

    @State private var selectedMood: DailyMood = .calm
    @State private var noteText: String = ""
    @State private var savedPulse = false

    var body: some View {
        let lang = settings.language
        let todayStr = JalaliCalendarEngine.formattedJalaliFull(Date(), lang: lang)

        ZStack {
            PastelGlassBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    // Today's Mood Check-In Card
                    VStack(spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(lang == .fa ? "امروز حالت چطوره؟" : "How are you feeling today?")
                                    .font(.title3.weight(.black))
                                Text(todayStr)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            CatBlobView(
                                catColor: selectedMood.catColor,
                                expression: selectedMood.catExpression,
                                accessory: selectedMood == .amazing ? .crown : .none
                            )
                            .frame(width: 74, height: 74)
                        }

                        // 5 Mood Selector Pills
                        HStack(spacing: 6) {
                            ForEach(DailyMood.allCases) { m in
                                let isSelected = selectedMood == m
                                Button {
                                    #if canImport(UIKit)
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    #endif
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.68)) {
                                        selectedMood = m
                                    }
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(m.emoji)
                                            .font(.title2)
                                        Text(m.label(lang: lang))
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(isSelected ? .white : .primary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(
                                        isSelected ? Color.accentColor : Color.primary.opacity(0.06),
                                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        TextField(
                            lang == .fa ? "یک جمله درباره امروزت بنویس (یا شکرگزاری روزانه)..." : "Write a quick note or gratitude for today...",
                            text: $noteText,
                            axis: .vertical
                        )
                        .lineLimit(2...4)
                        .font(.subheadline)
                        .padding(12)
                        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))

                        Button {
                            #if canImport(UIKit)
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                            #endif
                            withAnimation(.spring(response: 0.3)) {
                                store.saveEntry(date: Date(), mood: selectedMood, note: noteText)
                                savedPulse = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                                savedPulse = false
                            }
                        } label: {
                            Label(
                                savedPulse
                                    ? (lang == .fa ? "ثبت شد! ✨" : "Saved! ✨")
                                    : (lang == .fa ? "ثبت حال‌و‌هوای امروز" : "Save Today's Check-In"),
                                systemImage: savedPulse ? "checkmark.circle.fill" : "heart.text.square.fill"
                            )
                            .font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .liquidGlassPill()
                        }
                    }
                    .liquidGlassCard(cornerRadius: 26, padding: 16)

                    // Journal History
                    if !store.entries.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(lang == .fa ? "دفترچه روزهای گذشته" : "Journal History")
                                .font(.subheadline.weight(.black))
                                .padding(.horizontal, 4)

                            ForEach(store.entries) { item in
                                HStack(alignment: .top, spacing: 12) {
                                    Text(item.mood.emoji)
                                        .font(.title2)
                                        .frame(width: 44, height: 44)
                                        .background(item.mood.catColor.color.opacity(0.45), in: RoundedRectangle(cornerRadius: 14))

                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(item.mood.label(lang: lang))
                                                .font(.subheadline.weight(.black))
                                            Spacer()
                                            Text(JalaliCalendarEngine.formattedJalaliFull(item.date, lang: lang))
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                        if !item.note.isEmpty {
                                            Text(item.note)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                                .liquidGlassCard(cornerRadius: 20, padding: 14)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(lang == .fa ? "دفترچه حال‌و‌هوا" : "Mood Journal")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let existing = store.entry(for: Date()) {
                selectedMood = existing.mood
                noteText = existing.note
            }
        }
    }
}
