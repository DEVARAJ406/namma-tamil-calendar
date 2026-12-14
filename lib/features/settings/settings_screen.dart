import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/tamil_constants.dart';
import '../../core/localization/app_strings.dart';
import '../../services/notification_service.dart';
import 'city_selector_sheet.dart';
import 'privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  final AppState appState;
  const SettingsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final isTamil = appState.isTamil;
    final s = AppStrings(isTamil);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(s.language),
                subtitle: Text(isTamil ? 'தமிழ் (Tamil)' : 'English'),
                trailing: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('தமிழ்')),
                    ButtonSegment(value: false, label: Text('ENG')),
                  ],
                  selected: {isTamil},
                  onSelectionChanged: (val) => appState.setLanguage(val.first),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.location_city),
                title: Text(s.cityLocation),
                subtitle: Text(
                  '${appState.currentCity.displayName(isTamil)} (${appState.currentCity.timezoneName})',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => CitySelectorSheet(appState: appState),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.auto_awesome),
                title: Text(s.rasiPalan),
                subtitle: Text(
                  isTamil
                      ? TamilConstants.rasisTa[appState.selectedRasiIndex]
                      : TamilConstants.rasisEn[appState.selectedRasiIndex],
                ),
                trailing: DropdownButton<int>(
                  value: appState.selectedRasiIndex,
                  underline: const SizedBox.shrink(),
                  items: List.generate(
                    12,
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                        '${TamilConstants.rasiSymbols[i]} ${isTamil ? TamilConstants.rasisTa[i] : TamilConstants.rasisEn[i].split(" ").first}',
                      ),
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) appState.setSelectedRasi(v);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.palette_outlined),
                    const SizedBox(width: 12),
                    Text(
                      s.theme,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode_outlined, size: 18),
                        label: Text(isTamil ? 'வெள்ளை (பகல்)' : 'Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode_outlined, size: 18),
                        label: Text(isTamil ? 'இருள் (இரவு)' : 'Dark'),
                      ),
                    ],
                    selected: {
                      appState.themeMode == ThemeMode.dark
                          ? ThemeMode.dark
                          : ThemeMode.light,
                    },
                    onSelectionChanged: (v) => appState.setThemeMode(v.first),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.fontSize,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text('${(appState.fontScale * 100).round()}%'),
                  ],
                ),
                Slider(
                  min: 0.9,
                  max: 1.25,
                  divisions: 7,
                  value: appState.fontScale.clamp(0.9, 1.25),
                  onChanged: (v) => appState.setFontScale(v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_outlined),
                title: Text(
                  isTamil ? 'பண்டிகை முன் அறிவிப்புகள்' : 'Festival Eve Alerts',
                ),
                subtitle: Text(
                  isTamil
                      ? 'விழாக்களுக்கு ஒரு நாள் முன்பு காலை 7:00 மணிக்கு'
                      : 'Notify at 7:00 AM one day before major festivals',
                ),
                value: appState.festivalAlertsEnabled,
                onChanged: (v) => appState.setFestivalAlertsEnabled(v),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.notification_important_outlined),
                title: Text(
                  isTamil ? 'அறிவிப்பைச் சோதிக்கவும்' : 'Test Notification Alert',
                ),
                subtitle: Text(
                  isTamil
                      ? 'நினைவூட்டல் அலாரம் சரியாக வேலை செய்கிறதா என பார்க்க'
                      : 'Verify local offline notification delivery on this phone',
                ),
                trailing: FilledButton.tonal(
                  onPressed: () async {
                    await NotificationService.instance
                        .triggerTestNotification(isTamil: isTamil);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isTamil
                                ? 'சோதனை அறிவிப்பு அனுப்பப்பட்டது!'
                                : 'Test notification triggered!',
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(isTamil ? 'சோதி' : 'Test'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.sync),
                title: Text(
                  isTamil ? 'காலண்டர் தரவு புதுப்பிப்பு' : 'Check Calendar Updates',
                ),
                subtitle: Text(
                  isTamil
                      ? 'பிறை மற்றும் அரசு விடுமுறை திருத்தங்களை சரிபார்க்கவும்'
                      : 'Check remote festival & moon-sighting updates',
                ),
                onTap: () async {
                  final res = await appState.syncRemoteContent();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(isTamil ? res.messageTa : res.messageEn),
                      ),
                    );
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: Text(
                  isTamil ? 'பஞ்சாங்க கணித முறை' : 'Panchangam Tradition',
                ),
                subtitle: Text(
                  isTamil
                      ? AppConstants.panchangamMethodTa
                      : AppConstants.panchangamMethodEn,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(s.privacyPolicy),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PrivacyPolicyScreen(isTamil: isTamil),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${AppConstants.appNameEn} • v${AppConstants.versionLabel}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
