# 🐾 CatCal — Bilingual Persian Calendar & Super-App (SwiftUI + Liquid Glass)

A native iOS **SwiftUI** Persian (Jalali) Calendar & Super-App combining **iOS 26 Liquid Glass** (with seamless `.ultraThinMaterial` fallback on iOS 17/18) and **Pastel Cat-Blob** interactive mascots.

> **Designed & Built by:** Ehsan Fazli (احسان فضلی)

---

## ✨ Phase 1 (Implemented)

- **Bilingual Persian (RTL) + English (LTR):** Instant in-app switcher in the toolbar & Settings.
- **Exact Jalali (Shamsi) Calendar:** Native Foundation `Calendar(.persian)` + Gregorian & Hijri conversions, Saturday-first grid, Friday highlights, and official Iranian public holidays (`1404–1405`) + Persian cultural occasions (Yalda, Mehregan, Sepandarmazgan, Tirgan, etc.).
- **Birthdays & Personal Events:** Persistent storage, yearly Jalali birthday countdowns, custom mascot colors, and local `UserNotifications` reminders.
- **Glass-First × Pastel Cat-Blob UI:** Translucent frosted Liquid Glass cards over drifting pastel ambient orbs + interactive `CatBlobView` SwiftUI Canvas mascots with spring boop & haptics.
- **Modular Super-App Hub (Ready for Phase 2):** Pre-wired architecture for **Tabriz Metro**, **USDT / FX / Gold Live Prices**, **Weather**, **To-Do & Habit Tracker**, and **Lock Screen Widgets**.

---

## 🚀 Building & Deploying to iPhone from Linux with `xtool`

1. **Install Swift & `xtool` on Linux:**
   Follow the official `xtool` guide at https://xtool.sh (installs Swift + `xtool` + Darwin SDK).
2. **Run one-time `xtool` setup** (signs in with your Apple ID and installs the iOS SDK):
   ```bash
   xtool setup
   ```
3. **Connect your iPhone via USB** (unlock & tap *Trust This Computer*), then build & install directly:
   ```bash
   cd /home/ehsan/.gemini/antigravity/scratch/CatCal
   xtool dev
   ```
