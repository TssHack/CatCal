import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var notifGranted: Bool? = nil
    @State private var testSent = false

    var body: some View {
        let lang = settings.language

        NavigationStack {
            ZStack {
                PastelGlassBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Mascot Live Preview
                        VStack(spacing: 10) {
                            CatBlobView(
                                catColor: settings.mascotColor,
                                expression: .happy,
                                accessory: settings.mascotAccessory
                            )
                            .frame(width: 108, height: 108)

                            Text(
                                settings.userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                    ? "CatCal"
                                    : (lang == .fa ? "سلام \(settings.userName) ✨" : "Hi \(settings.userName) ✨")
                            )
                            .font(.title2.weight(.black))

                            Text(AppStrings.designedBy(lang))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .liquidGlassCard(cornerRadius: 26, padding: 20)

                        // User Name for Personalized Reminders & Notifications
                        VStack(alignment: .leading, spacing: 10) {
                            Label(
                                lang == .fa ? "نام شما (برای یادآوری‌ها و نوتیفیکیشن)" : "Your Name (for Reminders & Alerts)",
                                systemImage: "person.crop.circle.fill"
                            )
                            .font(.subheadline.weight(.bold))

                            TextField(
                                lang == .fa ? "مثلاً: احسان" : "e.g., Ehsan",
                                text: $settings.userName
                            )
                            .font(.body.weight(.semibold))
                            .padding(12)
                            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
                        }
                        .liquidGlassCard(cornerRadius: 22, padding: 16)

                        // Apple System Appearance (System / Light / Dark) + Optional Color Aura
                        VStack(alignment: .leading, spacing: 14) {
                            Label(
                                lang == .fa ? "ظاهر (دارک و لایت اپل)" : "Appearance (Apple Light / Dark)",
                                systemImage: "circle.lefthalf.filled"
                            )
                            .font(.subheadline.weight(.bold))

                            Picker("", selection: $settings.appearanceMode) {
                                ForEach(AppAppearanceMode.allCases) { mode in
                                    Text(mode.label(lang: lang)).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)

                            Divider()

                            Text(lang == .fa ? "افکت رنگی پس‌زمینه (اختیاری)" : "Optional Ambient Color Effect")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(AmbientAccentStyle.allCases) { style in
                                        let isSelected = settings.ambientAccent == style
                                        Button {
                                            withAnimation(.spring(response: 0.3)) {
                                                settings.ambientAccent = style
                                            }
                                        } label: {
                                            HStack(spacing: 6) {
                                                Circle()
                                                    .fill(style.tintColor ?? Color.primary.opacity(0.25))
                                                    .frame(width: 14, height: 14)
                                                Text(style.label(lang: lang))
                                                    .font(.caption.weight(.bold))
                                            }
                                            .foregroundStyle(isSelected ? .white : .primary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(
                                                isSelected ? style.accentColor : Color.primary.opacity(0.06),
                                                in: Capsule()
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }

                            Divider()

                            Text(lang == .fa ? "افکت بارش فصلی (برگ پاییزی، برف، شکوفه)" : "Seasonal Falling Effect (Blossoms, Leaves, Snow)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(SeasonalEffectMode.allCases) { sMode in
                                        let isSelected = settings.seasonalEffect == sMode
                                        Button {
                                            withAnimation(.spring(response: 0.3)) {
                                                settings.seasonalEffect = sMode
                                            }
                                        } label: {
                                            Text(sMode.label(lang: lang))
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(isSelected ? .white : .primary)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(
                                                    isSelected ? Color.accentColor : Color.primary.opacity(0.06),
                                                    in: Capsule()
                                                )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .liquidGlassCard(cornerRadius: 22, padding: 16)

                        // Language Switcher
                        VStack(alignment: .leading, spacing: 10) {
                            Label(AppStrings.languageSection(lang), systemImage: "globe")
                                .font(.subheadline.weight(.bold))

                            Picker("", selection: $settings.language) {
                                ForEach(AppLanguage.allCases) { l in
                                    Text(l.displayName).tag(l)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        .liquidGlassCard(cornerRadius: 22, padding: 16)

                        // Mascot Color & Accessory
                        VStack(alignment: .leading, spacing: 14) {
                            Label(AppStrings.mascotSection(lang), systemImage: "pawprint.fill")
                                .font(.subheadline.weight(.bold))

                            HStack(spacing: 12) {
                                ForEach(CatBlobColor.allCases) { c in
                                    Circle()
                                        .fill(c.color)
                                        .frame(width: 36, height: 36)
                                        .overlay(
                                            Circle().strokeBorder(
                                                Color.primary,
                                                lineWidth: settings.mascotColor == c ? 3 : 1
                                            )
                                        )
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.25)) {
                                                settings.mascotColor = c
                                            }
                                        }
                                }
                            }

                            Picker("", selection: $settings.mascotAccessory) {
                                Text(lang == .fa ? "ساده" : "None").tag(CatBlobAccessory.none)
                                Text(lang == .fa ? "پاپیون صورتی" : "Pink Bow").tag(CatBlobAccessory.pinkBow)
                                Text(lang == .fa ? "پاپیون بنفش" : "Purple Bow").tag(CatBlobAccessory.purpleBow)
                                Text(lang == .fa ? "تاج" : "Crown").tag(CatBlobAccessory.crown)
                            }
                            .pickerStyle(.segmented)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .liquidGlassCard(cornerRadius: 22, padding: 16)

                        // Notifications Permission + Test Alert
                        VStack(alignment: .leading, spacing: 10) {
                            Label(AppStrings.notificationsSection(lang), systemImage: "bell.badge.fill")
                                .font(.subheadline.weight(.bold))

                            Button {
                                NotificationManager.shared.requestAuthorization { granted in
                                    notifGranted = granted
                                }
                            } label: {
                                HStack {
                                    Text(AppStrings.enableNotifications(lang))
                                        .font(.subheadline.weight(.bold))
                                    Spacer()
                                    if let granted = notifGranted {
                                        Image(systemName: granted ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .foregroundStyle(granted ? .green : .red)
                                    }
                                }
                                .padding(12)
                                .liquidGlassPill()
                            }

                            Button {
                                NotificationManager.shared.requestAuthorization { granted in
                                    if granted {
                                        NotificationManager.shared.sendTestNotification(
                                            lang: lang,
                                            userName: settings.userName
                                        )
                                        testSent = true
                                    }
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "paperplane.fill")
                                    Text(
                                        testSent
                                            ? (lang == .fa ? "ارسال شد (۳ ثانیه دیگر)" : "Sent! (arrives in 3s)")
                                            : (lang == .fa ? "ارسال نوتیفیکیشن آزمایشی با اسم من" : "Send Personalized Test Alert")
                                    )
                                    .font(.caption.weight(.bold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(10)
                                .liquidGlassPill()
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .liquidGlassCard(cornerRadius: 22, padding: 16)
                    }
                    .padding(16)
                }
            }
            .navigationTitle(AppStrings.settingsTitle(lang))
        }
    }
}
