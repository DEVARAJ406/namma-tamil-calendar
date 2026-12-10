import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_strings.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final bool isTamil;
  const PrivacyPolicyScreen({super.key, required this.isTamil});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isTamil);
    return Scaffold(
      appBar: AppBar(title: Text(s.privacyPolicy)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(
            context,
            isTamil ? '1. தரவு சேமிப்பு (Offline First)' : '1. Offline-First Storage',
            isTamil
                ? 'நம்ம தமிழ் காலண்டர் உங்கள் தனிப்பட்ட நினைவூட்டல்கள், விருப்பத் தேதிகள், நகரத் தேர்வு மற்றும் மொழி அமைப்புகளை உங்கள் சாதனத்தில் உள்ள SQLite மற்றும் SharedPreferences-இல் மட்டுமே பாதுகாப்பாக சேமிக்கிறது.'
                : 'Namma Tamil Calendar stores your personal reminders, favourite dates, selected city, and display preferences locally on your device. No account login or contact list access is required.',
          ),
          _section(
            context,
            isTamil ? '2. இருப்பிடத் தகவல்' : '2. Location & City Selection',
            isTamil
                ? 'பஞ்சாங்கம் மற்றும் சூரிய உதயம் கணக்கிட நீங்கள் தேர்ந்தெடுக்கும் நகரம் மட்டுமே பயன்படுத்தப்படுகிறது. GPS இருப்பிட அனுமதி கட்டாயமில்லை.'
                : 'We use your manually selected city coordinates solely to compute local sunrise, sunset, and Drik Panchangam timings. Background GPS tracking is not used.',
          ),
          _section(
            context,
            isTamil ? '3. விளம்பரங்கள் (Google AdMob)' : '3. Advertising (Google AdMob)',
            isTamil
                ? 'இந்த செயலியில் Google Mobile Ads (AdMob) SDK மூலம் பேனர் மற்றும் நேட்டிவ் விளம்பரங்கள் காட்டப்படுகின்றன. விளம்பர ஒப்புதல் தேவைப்படும் பகுதிகளில் Google UMP படிவம் பயன்படுத்தப்படும்.'
                : 'This app uses Google AdMob to display non-intrusive banner, native, and frequency-capped ads. AdMob may collect device advertising identifiers in accordance with Google policies and regional consent (UMP).',
          ),
          _section(
            context,
            isTamil ? '4. பஞ்சாங்கம் & விடுமுறை ஆதாரங்கள்' : '4. Data Sources & Accuracy',
            isTamil
                ? 'தமிழ்நாடு அரசு விடுமுறைகள் G.O.(Ms.) No.613 (06.10.2026) அடிப்படையிலானது. இஸ்லாமியப் பண்டிகைகள் பிறை தரிசனத்திற்கு உட்பட்டவை. பஞ்சாங்கம் திருக் (லஹிரி) கணித முறையில் கணக்கிடப்படுகிறது.'
                : 'Tamil Nadu public holidays follow G.O.(Ms.) No.613 (Gazette No.437). Islamic festival dates marked Provisional are subject to moon sighting. Panchangam uses Drik (Lahiri Ayanamsa) astronomical calculations.',
          ),
          _section(
            context,
            isTamil ? '5. தொடர்பு கொள்ள' : '5. Contact',
            '${AppConstants.appNameEn} (${AppConstants.packageId})\n${AppConstants.developerEmail}',
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(height: 1.45)),
          ],
        ),
      ),
    );
  }
}
