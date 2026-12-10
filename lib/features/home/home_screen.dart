import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../data/datasets/rasi_palan_data.dart';
import '../../services/calendar_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../muhurtham/muhurtham_screen.dart';
import '../rasi_palan/rasi_palan_screen.dart';
import '../reminders/reminders_screen.dart';
import '../settings/city_selector_sheet.dart';

class HomeScreen extends StatelessWidget {
  final AppState appState;
  final void Function(int tabIndex) onNavigateTab;

  const HomeScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final isTamil = appState.isTamil;
    final s = AppStrings(isTamil);
    final today = DateTime.now();
    final city = appState.currentCity;
    final td = CalendarService.instance.getTamilDate(today, city);
    final panchangam = appState.panchangamFor(today);
    final todayEvents = appState.eventsForDate(today);
    final upcoming = appState.upcomingEvents(limit: 4);
    final myRasi = RasiPalanData.getForRasi(appState.selectedRasiIndex);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Daily Tamil Calendar Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.templeMaroon, AppTheme.saffronAmber],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '2027 • ${isTamil ? td.tamilYearTa : td.tamilYearEn}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          InkWell(
                            onTap: () => showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => CitySelectorSheet(appState: appState),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on,
                                      size: 14, color: Colors.white),
                                  const SizedBox(width: 4),
                                  Text(
                                    city.displayName(isTamil),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        DateFormatters.formatGregorianLong(today, isTamil),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isTamil
                            ? '${td.tamilMonthTa} ${td.tamilDay} • திருவள்ளுவர் ஆண்டு ${td.thiruvalluvarYear}'
                            : '${td.tamilMonthEn} ${td.tamilDay} • Thiruvalluvar Year ${td.thiruvalluvarYear}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.wb_twilight,
                              color: Colors.white70, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            '${panchangam.sunrise}  /  ${panchangam.sunset}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      if (todayEvents.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            todayEvents.map((e) => e.displayName(isTamil)).join(' • '),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                if (!appState.hasUserChosenCity) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.location_on,
                          color: AppTheme.templeMaroon),
                      title: Text(
                        isTamil ? 'உங்கள் நகரத்தைத் தேர்ந்தெடுக்கவும்' : 'Select Your City',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        isTamil
                            ? 'சரியான சூரிய உதயம் மற்றும் இராகு கால நேரத்திற்கு'
                            : 'For accurate sunrise, sunset & Rahu Kalam timings',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => CitySelectorSheet(appState: appState),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                Text(
                  s.quickAccess,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.55,
                  children: [
                    _featureCard(
                      context,
                      Icons.calendar_month,
                      s.monthlyCalendar,
                      () => onNavigateTab(1),
                    ),
                    _featureCard(
                      context,
                      Icons.wb_sunny,
                      s.dailyPanchangam,
                      () => onNavigateTab(2),
                    ),
                    _featureCard(
                      context,
                      Icons.celebration,
                      s.festivalsHolidays,
                      () => onNavigateTab(3),
                    ),
                    _featureCard(
                      context,
                      Icons.notifications_active,
                      s.reminders,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RemindersScreen(appState: appState),
                        ),
                      ),
                    ),
                    _featureCard(
                      context,
                      Icons.verified,
                      s.muhurtham,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MuhurthamScreen(appState: appState),
                        ),
                      ),
                    ),
                    _featureCard(
                      context,
                      Icons.auto_awesome,
                      s.rasiPalan,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RasiPalanScreen(appState: appState),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Text(
                  s.todaySummary,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _summaryRow(
                          s.tithi,
                          isTamil
                              ? '${panchangam.pakshaTa} ${panchangam.tithiTa}'
                              : '${panchangam.pakshaEn} ${panchangam.tithiEn}',
                        ),
                        const Divider(),
                        _summaryRow(
                          s.nakshatram,
                          isTamil ? panchangam.nakshatramTa : panchangam.nakshatramEn,
                        ),
                        const Divider(),
                        _summaryRow(s.nallaNeram, panchangam.nallaNeramMorning),
                        const Divider(),
                        _summaryRow(s.rahuKalam, panchangam.rahuKalam),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => onNavigateTab(2),
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: Text(s.viewDetails),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Text(
                  s.upcomingFestivals,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                ...upcoming.map((ev) {
                  final daysLeft = ev.date
                      .difference(DateTime(today.year, today.month, today.day))
                      .inDays;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: ev.isGovernmentHoliday
                            ? AppTheme.holidayRed.withValues(alpha: 0.14)
                            : AppTheme.templeGold.withValues(alpha: 0.16),
                        child: Icon(
                          ev.isGovernmentHoliday ? Icons.flag : Icons.celebration,
                          color: ev.isGovernmentHoliday
                              ? AppTheme.holidayRed
                              : AppTheme.templeGold,
                        ),
                      ),
                      title: Text(
                        ev.displayName(isTamil),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        DateFormatters.formatGregorianShort(ev.date, isTamil),
                      ),
                      trailing: Chip(
                        label: Text(
                          daysLeft == 0
                              ? s.todayLabel
                              : daysLeft == 1
                                  ? s.tomorrowLabel
                                  : '$daysLeft ${s.daysLeft}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      onTap: () {
                        appState.selectDate(ev.date);
                        onNavigateTab(2);
                      },
                    ),
                  );
                }),

                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppTheme.templeMaroon.withValues(alpha: 0.12),
                      child: Text(
                        myRasi.symbol,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    title: Text(
                      '${s.rasiPalan}: ${isTamil ? myRasi.rasiTa : myRasi.rasiEn}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      isTamil ? myRasi.careerTa : myRasi.careerEn,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RasiPalanScreen(appState: appState),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const AdBannerWidget(),
      ],
    );
  }

  Widget _featureCard(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 28,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
