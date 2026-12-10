import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/calendar_day.dart';
import '../../services/share_export_service.dart';
import '../../shared/widgets/tamil_date_badge.dart';
import '../reminders/add_reminder_sheet.dart';

class DayDetailSheet extends StatelessWidget {
  final AppState appState;
  final CalendarDay calendarDay;
  final VoidCallback onOpenFullPanchangam;

  const DayDetailSheet({
    super.key,
    required this.appState,
    required this.calendarDay,
    required this.onOpenFullPanchangam,
  });

  @override
  Widget build(BuildContext context) {
    final isTamil = appState.isTamil;
    final s = AppStrings(isTamil);
    final date = calendarDay.gregorianDate;
    final iso = DateFormatters.toIsoDate(date);
    final p = appState.panchangamFor(date);
    final dayEvents = appState.eventsForDate(date);
    final isFav = appState.favouriteDates.contains(iso);
    final td = calendarDay.tamilDate;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [AppTheme.templeMaroon, AppTheme.saffronAmber],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          DateFormatters.formatGregorianLong(date, isTamil),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          appState.toggleFavourite(
                            date,
                            '${td.tamilMonthEn} ${td.tamilDay}',
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isTamil
                        ? '${td.tamilYearTa} வருடம் • ${td.tamilMonthTa} ${td.tamilDay} • திருவள்ளுவர் ஆண்டு ${td.thiruvalluvarYear}'
                        : '${td.tamilYearEn} Year • ${td.tamilMonthEn} ${td.tamilDay} • Thiruvalluvar ${td.thiruvalluvarYear}',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isTamil ? td.ayanamTa : td.ayanamEn} • ${appState.currentCity.displayName(isTamil)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (calendarDay.isGovernmentHoliday)
                  TamilDateBadge(
                    label: s.govtHoliday,
                    color: AppTheme.holidayRed,
                    icon: Icons.account_balance,
                  ),
                if (p.isAmavasai)
                  TamilDateBadge(
                    label: isTamil ? 'அமாவாசை' : 'Amavasai',
                    color: Colors.indigo,
                    icon: Icons.brightness_2,
                  ),
                if (p.isPournami)
                  TamilDateBadge(
                    label: isTamil ? 'பௌர்ணமி' : 'Pournami',
                    color: Colors.orange.shade800,
                    icon: Icons.circle_outlined,
                  ),
                if (p.isPradosham)
                  TamilDateBadge(
                    label: isTamil ? 'பிரதோஷம்' : 'Pradosham',
                    color: Colors.teal,
                    icon: Icons.temple_hindu,
                  ),
                if (p.isEkadashi)
                  TamilDateBadge(
                    label: isTamil ? 'ஏகாதசி' : 'Ekadashi',
                    color: Colors.deepPurple,
                    icon: Icons.auto_awesome,
                  ),
                if (p.isKrithigai)
                  TamilDateBadge(
                    label: isTamil ? 'கிருத்திகை' : 'Krithigai',
                    color: Colors.amber.shade900,
                    icon: Icons.star,
                  ),
                if (calendarDay.isMuhurtham)
                  TamilDateBadge(
                    label: isTamil ? 'சுப முகூர்த்தம்' : 'Muhurtham',
                    color: AppTheme.auspiciousGreen,
                    icon: Icons.verified,
                  ),
                if (p.isKariNaal)
                  TamilDateBadge(
                    label: isTamil ? 'கரிநாள்' : 'Kari Naal',
                    color: Colors.brown,
                    icon: Icons.info_outline,
                  ),
              ],
            ),
            if (dayEvents.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                s.festivalsHolidays,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...dayEvents.map(
                (ev) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      ev.isGovernmentHoliday
                          ? Icons.flag
                          : Icons.celebration,
                      color: ev.isGovernmentHoliday
                          ? AppTheme.holidayRed
                          : AppTheme.templeGold,
                    ),
                    title: Text(
                      ev.displayName(isTamil),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ev.displayDescription(isTamil)),
                        if (ev.isProvisional)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              s.provisionalNotice,
                              style: TextStyle(
                                color: Colors.orange.shade800,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _row(s.sunrise, p.sunrise, s.sunset, p.sunset),
                    const Divider(),
                    _row(
                      s.tithi,
                      isTamil ? '${p.pakshaTa} ${p.tithiTa}' : '${p.pakshaEn} ${p.tithiEn}',
                      s.nakshatram,
                      isTamil ? p.nakshatramTa : p.nakshatramEn,
                    ),
                    const Divider(),
                    _row(
                      '${s.nallaNeram} (${s.morning})',
                      p.nallaNeramMorning,
                      '${s.nallaNeram} (${s.evening})',
                      p.nallaNeramEvening,
                    ),
                    const Divider(),
                    _row(s.rahuKalam, p.rahuKalam, s.yamagandam, p.yamagandam),
                    const Divider(),
                    _row(
                      s.kuligai,
                      p.kuligai,
                      s.chandrashtamam,
                      isTamil ? p.chandrashtamamTa : p.chandrashtamamEn,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add_alert_outlined),
                    label: Text(s.addReminder),
                    onPressed: () {
                      Navigator.pop(context);
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => AddReminderSheet(
                          appState: appState,
                          initialDate: date,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.share),
                    label: Text(isTamil ? 'பகிர்' : 'Share'),
                    onPressed: () {
                      ShareExportService.instance.shareDailyPanchangamText(
                        date: date,
                        tamilDate: td,
                        panchangam: p,
                        city: appState.currentCity,
                        dayEvents: dayEvents,
                        isTamil: isTamil,
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              icon: const Icon(Icons.wb_sunny_outlined),
              label: Text(
                isTamil ? 'முழு பஞ்சாங்கம் பார்க்க' : 'View Full Panchangam',
              ),
              onPressed: () {
                appState.selectDate(date);
                Navigator.pop(context);
                onOpenFullPanchangam();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _row(String k1, String v1, String k2, String v2) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k1, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(v1, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(k2, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(v2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}
