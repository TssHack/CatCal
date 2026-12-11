<div align="center">

<img src="./Sources/CatCal/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" alt="CatCal App Icon" width="116" height="116" />

# 🐾 CatCal

**A native iOS 26 Liquid Glass Persian (Jalali) Calendar, Tabriz Metro Navigator & Everyday Super-App — brought to life with interactive Pastel Cat-Blob mascots.**

[![Release](https://img.shields.io/github/v/release/TssHack/CatCal?style=for-the-badge&color=B5DAFF&labelColor=111111)](https://github.com/TssHack/CatCal/releases/latest)
[![iOS](https://img.shields.io/badge/iOS-17%20%E2%80%94%2026%20Liquid%20Glass-FFE2EC?style=for-the-badge&logo=apple&logoColor=111111&labelColor=111111)](https://github.com/TssHack/CatCal/releases/latest)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Xcode%2026-E2F8B8?style=for-the-badge&logo=swift&logoColor=111111&labelColor=111111)](https://swift.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-F5ECFF?style=for-the-badge&labelColor=111111)](./LICENSE)

[⬇️ Download Latest `.ipa`](https://github.com/TssHack/CatCal/releases/latest) · [📸 Screenshots](#-screenshots) · [✨ Features](#-features) · [📱 Widget Ecosystem](#-unified-5-widget-ecosystem) · [🛠 Build From Source](#-build-from-source)

<br />

<img src="./docs/posters/catcal-github-banner.png" alt="CatCal iOS 26 Liquid Glass Showcase" width="100%" />

</div>

---

## 📸 Screenshots

<div align="center">

| Calendar & Occasions (Dark) | Calendar (Light Mode) | Tabriz Metro Live Map | Daily Timeline & Tasks |
| :---: | :---: | :---: | :---: |
| <img src="./docs/screenshots/01-calendar-dark.png" width="210" alt="Calendar Dark" /> | <img src="./docs/screenshots/02-calendar-light.png" width="210" alt="Calendar Light" /> | <img src="./docs/screenshots/03-tabriz-metro-map.png" width="210" alt="Tabriz Metro" /> | <img src="./docs/screenshots/04-tasks-timeline.png" width="210" alt="Tasks Timeline" /> |

| 7-Day Habits Matrix | Live Countdowns | Weather Forecast | Daily Hydration |
| :---: | :---: | :---: | :---: |
| <img src="./docs/screenshots/05-habits-matrix.png" width="210" alt="Habits Matrix" /> | <img src="./docs/screenshots/06-countdowns.png" width="210" alt="Countdowns" /> | <img src="./docs/screenshots/07-weather.png" width="210" alt="Weather" /> | <img src="./docs/screenshots/08-hydration.png" width="210" alt="Hydration" /> |

| Offline Prayer Times | Date Converter | Settings (Dark) | Settings (Light) |
| :---: | :---: | :---: | :---: |
| <img src="./docs/screenshots/09-prayer-times.png" width="210" alt="Prayer Times" /> | <img src="./docs/screenshots/12-date-converter.png" width="210" alt="Date Converter" /> | <img src="./docs/screenshots/10-settings-dark.png" width="210" alt="Settings Dark" /> | <img src="./docs/screenshots/11-settings-light.png" width="210" alt="Settings Light" /> |

</div>

---

## 🌟 Overview

**CatCal** is a crafted, zero-bloat native SwiftUI super-app designed for Iranian iPhone users — fully bilingual (**Persian RTL & English LTR**) and built from the ground up for **iOS 26 Liquid Glass** (`TabView` + `Tab(role: .search)`, `.glassEffect`, `.tabBarMinimizeBehavior(.onScrollDown)`) while gracefully adapting to iOS 17 and 18.

Instead of cluttered static themes, CatCal embraces **Apple's native System Light & Dark Mode** paired with optional user-customizable ambient color accents, **4-season falling ambient particles**, and expressive SwiftUI `Canvas` **Pastel Cat-Blob** mascots that blink, breathe, and celebrate with haptic feedback.

---

## ✨ Features

### 📅 Persian (Jalali) Calendar & Occasions
- **Exact Jalali (Shamsi) Calendar** powered by Foundation `Calendar(.persian)` with Saturday-first layout, horizontal swipe month switching, and quick Month/Year Jump sheet.
- **7 Full Years of Iranian Public Holidays (`1404–1410`)** sourced from [`IranHollidaysJSON`](https://github.com/iyazdanicharati/IranHollidaysJSON), alongside ancient Persian cultural festivals (Nowruz, Yalda, Mehregan, Tirgan, Sepandarmazgan, Sadeh).
- **Instant Triple-Calendar Conversion:** Jalali ↔ Gregorian ↔ Islamic (Hijri) + dedicated **Age Calculator**.
- **Birthdays, Personal Events & Personalized Notifications:** Yearly Jalali birthday countdowns and foreground/background `UserNotifications` addressed to you by name.

### 🚇 Tabriz Metro Line 1 (Offline + Live GPS)
- **Complete Official Timetables:** All 18 stations (`Eyl Goli` ↔ `Noor`, including `Salar Melli` hub) with automatic **Weekday (15 min)** vs. **Friday & Public Holiday (16 min)** switching synced directly to the Iranian holiday calendar.
- **Live Next-Train Countdown:** Real-time gliding train progress bar, favorite station pins, and a connected vertical Line 1 timeline showing the next departure at every station.
- **GPS Nearest Station & `MKDirections` Walking Route:** Finds the closest station to your live location, computes walking distance & time, draws the **street-by-street walking path** directly on `MapKit`, highlights the active Line 1 route segment, and calculates total door-to-door ETA.

### 🗓️ Productivity & Everyday Wellness Suite
- **Pro Daily Timeline & To-Do Planner:** Time-blocked vertical timeline with priority levels, categories, duration tags, live circular completion ring, and scheduled push reminders.
- **7-Day Habit Matrix & Pomodoro Timer:** Interactive 7-day habit check-in grid with daily streaks 🔥 and a built-in 25-minute Pomodoro focus timer.
- **Live Countdowns:** Real-time ticking countdowns (`D:H:M:S`) for **Nowruz 🌸**, **Christmas 🎄**, **Yalda 🍉**, **New Year 🎆**, **Sepandarmazgan 💖**, plus unlimited custom user countdowns.
- **Mood Journal:** Daily 5-mood Cat-Blob check-ins with gratitude notes and Jalali history.
- **Hydration Tracker:** Animated rising liquid wave gauge, `+250ml` haptic tracking, customizable daily goal, and 7-day bar chart.
- **Offline Prayer Times:** Astronomical calculation based on the **Institute of Geophysics, University of Tehran** for Tabriz & major Iranian cities.
- **Live Weather:** Real-time weather & 5-day forecast via Open-Meteo for Tabriz, Tehran, Mashhad, Isfahan, Shiraz, Rasht, and Kish.
- **Cat Card Studio (`1080×1080`):** Create custom pastel Cat-Blob greeting cards and share directly via native iOS `ShareLink`.

---

## 📱 Unified 5-Widget Ecosystem

CatCal ships with a cohesive **WidgetKit** extension supporting both **Lock Screen** and **Home Screen** in Dark & Light Mode:

| Widget | Supported Families | What It Shows |
| :--- | :--- | :--- |
| **Persian Calendar** | `accessoryInline`, `accessoryCircular`, `accessoryRectangular`, `systemSmall`, `systemMedium` | Today's Jalali date, Gregorian date, 7-day Persian week strip & Cat-Blob mascot |
| **Tabriz Metro Line 1** | `accessoryCircular`, `accessoryRectangular`, `systemSmall`, `systemMedium` | Live next departures toward Noor & Eyl Goli (auto-updating timeline) |
| **Nowruz & Christmas** | `accessoryCircular`, `accessoryRectangular`, `systemSmall`, `systemMedium` | Dual countdown to Nowruz & Christmas |
| **Season & Year Progress** | `accessoryCircular`, `systemSmall` | Current Persian season (🌸/🍃/🍁/❄️) & percentage of year elapsed |
| **CatCal Super Dashboard** | `systemMedium` | Unified view combining Jalali date, next Metro train & countdowns |

---

## 🎨 Appearance & Seasonal Effects

- **Apple Native Light / Dark / System Mode** (defaults to System).
- **Optional Ambient Color Glow** (Pure Apple, Sky Blue, Baby Pink, Lilac, Mint).
- **4-Season Falling Particles** (auto-detected from the current Jalali month, or selectable manually):
  - **Spring (Farvardin–Khordad):** Floating cherry blossom petals 🌸
  - **Summer (Tir–Shahrivar):** Fresh green leaves & sun sparkles 🍃
  - **Autumn (Mehr–Azar):** Tumbling amber & rust maple leaves 🍁
  - **Winter (Dey–Esfand):** Soft translucent snowflakes ❄️

---

## 📦 Installation (iPhone)

1. Download **`CatCal.ipa`** from the [Latest Release](https://github.com/TssHack/CatCal/releases/latest).
2. Sideload onto your iPhone using **AltStore**, **SideStore**, **Sideloadly**, or **TrollStore**.

---

## 🛠 Build From Source

CatCal uses **XcodeGen** (`project.yml`) and automatically builds unsigned `.ipa` releases on GitHub Actions using the **`macos-26`** (Xcode 26 / iOS 26 SDK) runner.

```bash
git clone https://github.com/TssHack/CatCal.git
cd CatCal
brew install xcodegen
xcodegen generate
open CatCal.xcodeproj
```

---

## 🙏 Credits & Data Sources

- **Designer & Developer:** **Ehsan Fazli (احسان فضلی)** — [@TssHack](https://github.com/TssHack)
- **Pastel Cat-Blob Design System:** Built with [`pastel-cat-blob-skill`](https://github.com/TssHack/pastel-cat-blob-skill)
- **Iranian Holidays (`1404–1410`):** [`iyazdanicharati/IranHollidaysJSON`](https://github.com/iyazdanicharati/IranHollidaysJSON)
- **Tabriz Metro Line 1:** Timetables from Tabriz Urban Railway Organization; route geometry from © OpenStreetMap contributors (ODbL)
- **Weather:** [Open-Meteo](https://open-meteo.com/)

---

## 📄 License

Licensed under the **MIT License** — see [`LICENSE`](./LICENSE) for details.
