import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../services/calendar_service.dart';
import '../../services/share_export_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../../shared/widgets/panchangam_timing_tile.dart';
import '../../shared/widgets/tamil_date_badge.dart';
import '../settings/city_selector_sheet.dart';

class PanchangamScreen extends StatelessWidget {
  final AppState appState;
  const PanchangamScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final isTamil = appState.isTamil;
    final s = AppStrings(isTamil);
    final date = appState.selectedDate;
    final city = appState.currentCity;
    final td = CalendarService.instance.getTamilDate(date, city);
    final p = appState.panchangamFor(date);
    final dayEvents = appState.eventsForDate(date);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Date Switcher Card (inspired by daily Tamil sheet in PDF p.25)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [AppTheme.templeMaroon, Color(0xFFD9534F)],
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => appState.selectDate(
                            date.subtract(const Duration(days: 1)),
                          ),
                          icon: const Icon(Icons.chevron_left, color: Colors.white, size: 30),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: date,
                                firstDate: DateTime(2025),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) appState.selectDate(picked);
                            },
                            child: Column(
                              children: [
                                Text(
                                  DateFormatters.formatGregorianLong(date, isTamil),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  isTamil
                                      ? '${td.ayanamTa} • ${td.tamilYearTa} • ${td.tamilMonthTa} ${td.tamilDay}'
                                      : '${td.ayanamEn} • ${td.tamilYearEn} • ${td.tamilMonthEn} ${td.tamilDay}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => appState.selectDate(
                            date.add(const Duration(days: 1)),
                          ),
                          icon: const Icon(Icons.chevron_right, color: Colors.white, size: 30),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.location_on, size: 16),
                          label: Text(city.displayName(isTamil)),
                          onPressed: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => CitySelectorSheet(appState: appState),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.share, size: 16),
                          label: Text(isTamil ? 'பகிர்' : 'Share'),
                          onPressed: () => ShareExportService.instance
                              .shareDailyPanchangamText(
                            date: date,
                            tamilDate: td,
                            panchangam: p,
                            city: city,
                            dayEvents: dayEvents,
                            isTamil: isTamil,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Special day tags
              if (p.isAmavasai ||
                  p.isPournami ||
                  p.isPradosham ||
                  p.isEkadashi ||
                  p.isKariNaal ||
                  dayEvents.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (p.isAmavasai)
                        TamilDateBadge(
                          label: isTamil ? 'அமாவாசை' : 'Amavasai',
                          color: Colors.indigo,
                        ),
                      if (p.isPournami)
                        TamilDateBadge(
                          label: isTamil ? 'பௌர்ணமி' : 'Pournami',
                          color: Colors.orange.shade800,
                        ),
                      if (p.isPradosham)
                        TamilDateBadge(
                          label: isTamil ? 'பிரதோஷம்' : 'Pradosham',
                          color: Colors.teal,
                        ),
                      if (p.isEkadashi)
                        TamilDateBadge(
                          label: isTamil ? 'ஏகாதசி' : 'Ekadashi',
                          color: Colors.deepPurple,
                        ),
                      if (p.isKariNaal)
                        TamilDateBadge(
                          label: isTamil ? 'கரிநாள்' : 'Kari Naal',
                          color: Colors.brown,
                        ),
                      ...dayEvents.map(
                        (e) => TamilDateBadge(
                          label: e.displayName(isTamil),
                          color: e.isGovernmentHoliday
                              ? AppTheme.holidayRed
                              : AppTheme.auspiciousGreen,
                        ),
                      ),
                    ],
                  ),
                ),

              // Nalla Neram Card
              Card(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: const BoxDecoration(
                        color: AppTheme.auspiciousGreen,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                      ),
                      child: Text(
                        s.nallaNeram,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    ListTile(
                      title: Text(s.morning),
                      trailing: Text(
                        p.nallaNeramMorning,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(s.evening),
                      trailing: Text(
                        p.nallaNeramEvening,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Gowri Nalla Neram Card
              Card(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: const BoxDecoration(
                        color: Color(0xFF00796B),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                      ),
                      child: Text(
                        s.gowriNallaNeram,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    ListTile(
                      title: Text(s.morning),
                      trailing: Text(
                        p.gowriMorning,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(s.evening),
                      trailing: Text(
                        p.gowriEvening,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 5 Limbs + Inauspicious Timings
              PanchangamTimingTile(
                label: '${s.sunrise} / ${s.sunset}',
                value: '${p.sunrise}  •  ${p.sunset}',
                subtitle: city.displayName(isTamil),
                icon: Icons.wb_twilight,
                accentColor: AppTheme.templeGold,
              ),
              PanchangamTimingTile(
                label: s.tithi,
                value: isTamil
                    ? '${p.pakshaTa} - ${p.tithiTa}'
                    : '${p.pakshaEn} - ${p.tithiEn}',
                subtitle: p.tithiEndTime,
                icon: Icons.brightness_4,
                accentColor: Colors.indigo,
              ),
              PanchangamTimingTile(
                label: s.nakshatram,
                value: isTamil ? p.nakshatramTa : p.nakshatramEn,
                subtitle: p.nakshatramEndTime,
                icon: Icons.star_outline,
                accentColor: Colors.deepPurple,
              ),
              PanchangamTimingTile(
                label: '${s.yogam} & ${s.karanam}',
                value: isTamil
                    ? '${p.yogamTa}  |  ${p.karanamTa}'
                    : '${p.yogamEn}  |  ${p.karanamEn}',
                icon: Icons.auto_fix_high,
                accentColor: Colors.teal,
              ),
              PanchangamTimingTile(
                label: s.rahuKalam,
                value: p.rahuKalam,
                icon: Icons.schedule,
                accentColor: AppTheme.holidayRed,
              ),
              PanchangamTimingTile(
                label: s.yamagandam,
                value: p.yamagandam,
                icon: Icons.warning_amber_rounded,
                accentColor: Colors.deepOrange,
              ),
              PanchangamTimingTile(
                label: s.kuligai,
                value: p.kuligai,
                icon: Icons.hourglass_bottom,
                accentColor: Colors.blueGrey,
              ),
              PanchangamTimingTile(
                label: s.chandrashtamam,
                value: isTamil ? p.chandrashtamamTa : p.chandrashtamamEn,
                icon: Icons.nightlight_round,
                accentColor: Colors.brown,
              ),
              PanchangamTimingTile(
                label: '${s.soolam} & ${s.pariharam}',
                value: isTamil
                    ? '${p.soolamTa}  •  ${p.pariharamTa}'
                    : '${p.soolamEn}  •  ${p.pariharamEn}',
                icon: Icons.explore_outlined,
                accentColor: AppTheme.templeMaroon,
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  p.calculationMethod,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        const AdBannerWidget(),
      ],
    );
  }
}
