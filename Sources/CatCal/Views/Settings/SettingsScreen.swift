import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var notifGranted: Bool? = nil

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
                            .frame(width: 112, height: 112)

                            Text("CatCal")
                                .font(.title2.weight(.black))

                            Text(AppStrings.designedBy(lang))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .liquidGlassCard(tint: settings.mascotColor.color, cornerRadius: 26, padding: 20)

                        // Language Switcher
                        VStack(alignment: .leading, spacing: 10) {
                            Text(AppStrings.languageSection(lang))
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
                            Text(AppStrings.mascotSection(lang))
                                .font(.subheadline.weight(.bold))

                            HStack(spacing: 12) {
                                ForEach(CatBlobColor.allCases) { c in
                                    Circle()
                                        .fill(c.color)
                                        .frame(width: 36, height: 36)
                                        .overlay(
                                            Circle().strokeBorder(
                                                CatCalPalette.ink,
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

                        // Notifications
                        VStack(alignment: .leading, spacing: 10) {
                            Text(AppStrings.notificationsSection(lang))
                                .font(.subheadline.weight(.bold))

                            Button {
                                NotificationManager.shared.requestAuthorization { granted in
                                    notifGranted = granted
                                }
                            } label: {
                                HStack {
                                    Label(AppStrings.enableNotifications(lang), systemImage: "bell.badge.fill")
                                        .font(.subheadline.weight(.bold))
                                    Spacer()
                                    if let granted = notifGranted {
                                        Image(systemName: granted ? "checkmark.circle.fill" : "xmark.circle.fill")
                                            .foregroundStyle(granted ? .green : .red)
                                    }
                                }
                                .padding(12)
                                .liquidGlassPill(tint: CatCalPalette.skyBlue)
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
