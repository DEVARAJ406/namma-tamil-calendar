# Namma Tamil Calendar — Project Status

**App Name:** Namma Tamil Calendar (நம்ம தமிழ் காலண்டர்)  
**Package ID:** `com.nammatamilcalendar.namma_tamil_calendar`  
**Platform:** Android (Flutter + Dart, Material 3)  
**Panchangam Tradition:** Drik Panchangam (Lahiri / Chitrapaksha Ayanamsa)  
**Target Year:** 2027 (Year-independent astronomical & database architecture for 2028+)

## Phase Completion Tracker

| Phase | Module | Status | Notes |
| --- | --- | --- | --- |
| Phase 1 | Project Setup & Clean Architecture | Completed | Folder structure, Material 3 Light/Dark themes, bilingual Tamil + English |
| Phase 2 | Tamil Calendar Engine | Completed | Solar Sankranti calculation, Parabhava -> Plavanga (14 Apr 2027), 12 months |
| Phase 3 | 2027 Holidays & Festivals Database | Completed | TN Govt G.O.(Ms.) No.613, Central, Bank, Hindu, Muslim (provisional flags), Christian |
| Phase 4 | Drik Panchangam Engine | Completed | City-aware Sunrise/Sunset, Tithi, Nakshatram, Yogam, Karanam, Rahu/Yamagandam/Kuligai, Nalla Neram |
| Phase 5 | Rasi Palan & Special Days | Completed | 12 Rasis (Daily/Weekly/Monthly), Amavasai, Pournami, Pradosham, Ekadashi, Sashti, Krithigai, Muhurtham |
| Phase 6 | Reminders & Local Notifications | Completed | Offline SQLite + `flutter_local_notifications`, Once/Daily/Weekly/Monthly/Yearly & advance alerts |
| Phase 7 | Offline SQLite & Cloud Sync Ready | Completed | 12-table schema, content versioning, Firebase/remote JSON sync adapter ready |
| Phase 8 | Monetization (Google AdMob) | Completed | Test Ad IDs for Banner, Native Template, Interstitial, App Open (non-intrusive policy) |
| Phase 9 | Automated Tests & CI Build | Completed | Unit tests, widget tests, GitHub Actions APK & AAB build workflow |
| Phase 10 | Play Store Preparation | Pending User Action | Upload keystore, real AdMob IDs, Firebase `google-services.json`, Play Console closed testing |

## Pending External Setup Before Play Store Production Release
1. Run GitHub Actions (or local Flutter SDK) to generate & download `app-debug.apk` for manual testing.
2. Create Google AdMob account & replace test IDs in `lib/config/ad_config.dart` and `scripts/configure_android.py`.
3. (Optional) Add Firebase `google-services.json` and enable `firebase_core`/`cloud_firestore` for live festival/moon-sighting updates.
4. Generate release upload keystore (`upload-keystore.jks`) and build signed `app-release.aab`.
5. Host public Privacy Policy URL and complete Google Play Console Data Safety, Ads, and 12-tester closed test requirements.
