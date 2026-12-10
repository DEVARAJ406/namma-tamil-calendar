# Google Play Store Deployment & Manual Testing Guide

## 1. Building & Manually Testing the APK
Because Flutter is configured with CI in `.github/workflows/build-apk.yml` (and `codemagic.yaml`):
1. Initialize Git inside `namma_tamil_calendar`:
   ```powershell
   cd "D:\Own todoList App\namma_tamil_calendar"
   git init
   git add .
   git commit -m "Complete Namma Tamil Calendar 2027 Flutter app"
   ```
2. Push to a new GitHub repository (`namma-tamil-calendar`):
   ```powershell
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/namma-tamil-calendar.git
   git push -u origin main
   ```
3. Open **GitHub → Actions → Build Namma Tamil Calendar APK & AAB**, wait ~4–6 minutes, and download `namma-tamil-calendar-debug-apk` (or `release-apk`) to install and manually test on your Android phone.
4. Or if you install Flutter locally (`C:\flutter`), run:
   ```powershell
   flutter create --platforms=android --org com.nammatamilcalendar --project-name namma_tamil_calendar .
   python scripts/configure_android.py
   flutter pub get
   flutter test
   flutter build apk --debug
   ```

## 2. Manual Testing Checklist on Android Device
- [ ] **Language Toggle**: Switch Tamil ↔ English on Home & Settings and verify Tamil fonts render cleanly.
- [ ] **City Location**: Pick Chennai, Salem, Coimbatore, Madurai, or London; verify Sunrise/Sunset and Rahu Kalam update.
- [ ] **Monthly Calendar**: Check Jan 2027 (Pongal Jan 15 = Thai 1) and Apr 2027 (Apr 14 = Chithirai 1, Plavanga).
- [ ] **Day Details & PDF**: Tap a date, bookmark as favourite, share text, and test PDF export.
- [ ] **Reminders**: Add a reminder 2 minutes from now, verify offline notification triggers, then test Settings → Test Notification Alert.
- [ ] **Themes & Offline**: Switch Light/Dark theme and enable Airplane mode to confirm 100% offline calendar access.

## 3. Preparing for Google Play Store Release
1. **Google AdMob Production IDs**:
   - Create an Android app in Google AdMob for `com.nammatamilcalendar.namma_tamil_calendar`.
   - Replace `ADMOB_TEST_APP_ID` in `scripts/configure_android.py`.
   - Replace all 4 Test Ad Unit IDs in `lib/config/ad_config.dart` (`banner`, `native`, `interstitial`, `appOpen`) with your live AdMob IDs.
2. **Release Signing Keystore**:
   - Generate your upload keystore (never commit `.jks` or `key.properties` to GitHub):
     ```powershell
     keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
     ```
   - Configure `android/key.properties` and signing config in `android/app/build.gradle.kts`, then build:
     ```powershell
     flutter build appbundle --release
     ```
3. **Firebase Remote Updates (Optional)**:
   - Create a Firebase project, download `google-services.json` into `android/app/`, or host a JSON manifest URL in `lib/config/firebase_config.dart` to push moon-sighting confirmations without releasing a new APK.
4. **Play Console Requirements**:
   - App Icon: `512 × 512` PNG
   - Feature Graphic: `1024 × 500` PNG
   - Store Screenshots (Phone + Tablet) in English & Tamil
   - Target SDK: Android 16 (API 36) — already set in `scripts/configure_android.py`
   - Public Privacy Policy URL matching the in-app Privacy Policy screen
   - Data Safety Form: Offline local storage; Google AdMob SDK device/ad identifiers
   - Ads Declaration: Yes, contains ads
   - Closed Testing: For personal Play Developer accounts created after Nov 13, 2023, run a 14-day closed test with at least 12 opted-in testers before applying for Production access.
