# Step-by-Step Google Play Store & AdMob Publishing Guide

**App Name:** Namma Tamil Calendar (நம்ம தமிழ் காலண்டர்)  
**Package ID:** `com.nammatamilcalendar.namma_tamil_calendar`  
**Target SDK:** Android 16 (API 36)  
**Build Format:** Signed Android App Bundle (`.aab`)

---

## Step 1: Download & Test the New Compact APK First
1. Push the latest changes to GitHub (`git push origin main`).
2. Open **GitHub → Actions** and click the latest **Build Namma Tamil Calendar APK & AAB** run.
3. Download **`namma-tamil-calendar-arm64-apk`** (~20–24 MB instead of 61 MB thanks to `--split-per-abi` + R8 shrinking).
4. Uninstall any older version on your Android phone, install `app-arm64-v8a-release.apk`, and verify:
   - App opens in **Light (White)** theme by default.
   - Top-bar sun/moon icon & **Settings → Theme** switch cleanly between Light and Dark.
   - Tamil/English switching, City selection, Monthly Calendar, Panchangam, Festivals, and Reminders all work smoothly.

---

## Step 2: Set Up Google AdMob & Get Your Live Ad IDs
*(Important: Never use test ads in your Play Store release, and never click your own live ads.)*

1. Go to https://admob.google.com and sign in with your Google account.
2. Click **Apps → Add App**:
   - Platform: **Android**
   - Is the app listed on a supported app store? Choose **No** (you will link it after Play Store approval).
   - App name: `Namma Tamil Calendar`
3. Copy your **AdMob App ID** (format: `ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`).
4. Inside that app, click **Ad units → Add ad unit** and create **4 Ad Units**:
   - **Banner** (for Home, Calendar, Panchangam, Festivals bottom banners)
   - **Native Advanced** (for Festival & Rasi Palan feed cards)
   - **Interstitial** (frequency-capped navigation transition)
   - **App Open** (shown when returning to app, frequency-capped)
5. Save the 4 Ad Unit IDs (format: `ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ`).

---

## Step 3: Create Your Upload Keystore (Required for Play Store)
Google Play requires every `.aab` to be signed with a private upload keystore. **Keep this file and passwords backed up safely — if lost, you cannot update the app without Play Console key reset.**

Run this once in PowerShell on Windows (JDK `keytool` is already installed on your PC):

```powershell
cd D:\
keytool -genkey -v -keystore namma-tamil-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

It will ask for a keystore password, key password, and your name/city/country (`IN`).  
Then convert the `.jks` file to Base64 so GitHub Actions can sign your `.aab` automatically:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("D:\namma-tamil-upload-keystore.jks")) | Set-Clipboard
```
*(This copies the Base64 text to your clipboard. Never commit `.jks` or `key.properties` to GitHub!)*

---

## Step 4: Add GitHub Secrets for Automatic Signed AAB + Live Ads
In your GitHub repo (`DEVARAJ406/namma-tamil-calendar`), open **Settings → Secrets and variables → Actions → New repository secret** and add:

| Secret Name | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64 string copied in Step 3 |
| `ANDROID_KEYSTORE_PASSWORD` | Your keystore password |
| `ANDROID_KEY_ALIAS` | `upload` |
| `ANDROID_KEY_PASSWORD` | Your key password |
| `ADMOB_APP_ID` | Live AdMob App ID (`ca-app-pub-...~...`) |
| `ADMOB_BANNER_ID` | Live Banner Ad Unit ID |
| `ADMOB_NATIVE_ID` | Live Native Ad Unit ID |
| `ADMOB_INTERSTITIAL_ID` | Live Interstitial Ad Unit ID |
| `ADMOB_APP_OPEN_ID` | Live App Open Ad Unit ID |

Then go to **Actions → Build Namma Tamil Calendar APK & AAB → Run workflow** (or push a small commit) and download **`namma-tamil-calendar-release-aab`** (`app-release.aab`). This `.aab` is signed and production-ready!

---

## Step 5: Host a Public Privacy Policy URL
Google Play requires a public webpage URL for your Privacy Policy (for example, using free **GitHub Pages** or **Google Sites**). Make sure the webpage matches the in-app Privacy Policy (`lib/features/settings/privacy_policy_screen.dart`):
- Offline local storage for reminders, favourites, language, and city preferences.
- No user login or contacts collection.
- Google AdMob SDK collects advertising ID / device metrics for ad delivery and regional consent (UMP).
- Contact email for user support.

---

## Step 6: Prepare Play Store Graphics & Bilingual Listing
Prepare these assets before submitting in Play Console:
- **App Icon:** `512 × 512` PNG (no alpha transparency issues, clean traditional Tamil calendar emblem)
- **Feature Graphic:** `1024 × 500` PNG
- **Phone Screenshots:** At least 2–4 screenshots (1080×1920 or 1080×2400) showing Home, Monthly Calendar, Panchangam, Festivals, and Reminders
- **Short Description (max 80 chars):**  
  `2027 Tamil Calendar, Drik Panchangam, TN Govt Holidays, Festivals & Reminders.`
- **Full Description:** Mention bilingual Tamil & English support, 2027 Tamil Nadu Govt Holidays (`G.O.(Ms.) No.613`), Hindu/Muslim/Christian festivals, Drik Panchangam timings, 12 Rasi Palan, Muhurtham dates, and offline reminders.

---

## Step 7: Upload & Publish in Google Play Console
1. Sign in to https://play.google.com/console with your developer account.
2. Click **Create app**:
   - App name: `Namma Tamil Calendar`
   - Default language: `English (India)` or `Tamil`
   - App / Game: **App**
   - Free / Paid: **Free** (monetized via AdMob ads)
3. Complete all **App content** questionnaires:
   - **Privacy Policy:** Paste your public URL from Step 5.
   - **Ads:** Select **Yes, my app contains ads**.
   - **Data safety:** Declare no user account required; App activity/Device IDs collected transiently/automatically by Google Mobile Ads SDK for Advertising; personal reminders stay on-device.
   - **Content rating:** Complete questionnaire (likely **Rated 3+ / Everyone**).
   - **Target audience:** Select appropriate age groups (e.g., `18 and over` or `13–15, 16–17, 18+`; avoid selecting young children unless using child-directed ad settings).
   - **App access:** All functionality works without login.
4. **Testing & Release:**
   - **Internal testing:** Upload `app-release.aab` and test on your own phone via Play Store link.
   - **Closed testing (required for personal accounts created after Nov 13, 2023):** Invite at least **12 testers** opted in continuously for **14 days**, collect feedback, and then click **Apply for Production**.
   - **Production:** Select countries (India, Singapore, Malaysia, Sri Lanka, UAE, UK, USA, etc. — or Worldwide) and submit for Google review.
5. **After Play Store Approval:**
   - Return to **AdMob → App settings → Link app** and link your live Google Play listing.
   - Add an `app-ads.txt` file to your developer website/GitHub Pages domain to maximize ad fill rate and eCPM.
