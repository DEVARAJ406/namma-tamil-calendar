# Namma Tamil Calendar (நம்ம தமிழ் காலண்டர்)

A complete, offline-first bilingual (**Tamil & English**) Android calendar application built with **Flutter & Dart** (Material 3), featuring a year-independent **Drik Panchangam (Lahiri Ayanamsa)** engine, official **2027 Tamil Nadu Government Holidays**, multi-faith **Festivals (Hindu, Muslim, Christian, National)**, **12 Rasi Palan**, **Muhurtham dates**, **Personal Reminders & Local Notifications**, **PDF & Image/Text Sharing**, and **Google AdMob** integration.

## Features Implemented
- **Home Dashboard**: Today's Gregorian & Tamil date, Tamil year (Parabhava / Plavanga), daily Panchangam summary, active city sunrise/sunset, upcoming festival countdown, quick-access grid, and daily Rasi Palan card.
- **Monthly Calendar**: Traditional Tamil-sheet-inspired monthly grid with Tamil day numbers inside every cell, Sunday & government holiday highlights, Amavasai/Pournami/Festival badges, month/year switcher (2027 & beyond), and tap-to-open Day Details.
- **Daily Panchangam**: Location-specific calculations for 10+ Tamil Nadu & global cities using Drik (Lahiri) astronomical math — Sunrise, Sunset, Tithi, Nakshatram, Yogam, Karanam, Rahu Kalam, Yamagandam, Kuligai, Nalla Neram, Gowri Nalla Neram, Chandrashtamam, Soolam/Pariharam, and Kari Naal.
- **Festivals & Holidays**: Separate categories for TN Government Holidays (`G.O.(Ms.) No.613`), Central Govt Holidays, Bank Holidays, Hindu, Muslim (with provisional moon-sighting badge), Christian, and Cultural observances, plus Special Days (Amavasai, Pournami, Pradosham, Ekadashi, Sashti, Krithigai, Ashtami/Navami) and Favourites.
- **Rasi Palan & Muhurtham**: 12 zodiac signs with Daily, Weekly, and Monthly predictions (Career, Money, Family, Health) + auspicious Muhurtham calendar for 2027.
- **Personal Reminders & Alerts**: Offline SQLite storage + `flutter_local_notifications` with One-time, Daily, Weekly, Monthly, Yearly repeat options and advance alerts (On time, 5m, 15m, 1 day before), plus instant notification self-test in Settings.
- **Search, Export & Sharing**: Search by festival, Tamil month, or Gregorian date; export monthly calendar or daily Panchangam as a printable PDF or shareable text.
- **Bilingual & Themes**: Instant Tamil / English switching, Light / Dark / System themes, and adjustable font scale.

## Build APK & Play Store AAB (GitHub Actions)
1. Push `namma_tamil_calendar` to a GitHub repository (`main` or `master` branch).
2. GitHub Actions (`.github/workflows/build-apk.yml`) automatically:
   - Generates Android platform files (`com.nammatamilcalendar.namma_tamil_calendar`) and configures `AndroidManifest.xml` & `build.gradle(.kts)` via `scripts/configure_android.py`.
   - Runs `dart format`, `flutter analyze`, and `flutter test`.
   - Builds `app-debug.apk`, `app-release.apk`, and Play Store `app-release.aab` targeting Android 16 (API 36).
3. Download the APK artifact from the GitHub Actions run to manually test on your Android phone.
4. See `docs/PLAY_STORE_GUIDE.md` before publishing to Google Play Console.
