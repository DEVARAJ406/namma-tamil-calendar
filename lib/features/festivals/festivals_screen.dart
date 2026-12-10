import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/festival_event.dart';
import '../../services/calendar_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import '../../shared/widgets/native_ad_card.dart';

class FestivalsScreen extends StatefulWidget {
  final AppState appState;
  const FestivalsScreen({super.key, required this.appState});

  @override
  State<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends State<FestivalsScreen> {
  String _selectedFilter = 'all';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final isTamil = widget.appState.isTamil;
    final s = AppStrings(isTamil);

    final filtered = widget.appState.events.where((e) {
      final matchesCat = switch (_selectedFilter) {
        'all' => true,
        'govt' => e.isGovernmentHoliday ||
            e.category == EventCategory.tnGovt ||
            e.category == EventCategory.centralGovt ||
            e.category == EventCategory.bank,
        'hindu' => e.category == EventCategory.hindu,
        'muslim' => e.category == EventCategory.muslim ||
            e.eventId.contains('03_10') ||
            e.eventId.contains('05_17') ||
            e.eventId.contains('06_15') ||
            e.eventId.contains('08_15'),
        'christian' => e.category == EventCategory.christian ||
            e.eventId.contains('03_26') ||
            e.eventId.contains('12_25'),
        'cultural' => e.category == EventCategory.cultural,
        _ => true,
      };
      if (!matchesCat) return false;
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return e.nameEn.toLowerCase().contains(q) ||
          e.nameTa.toLowerCase().contains(q) ||
          e.dateIso.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: isTamil
                  ? 'பண்டிகை அல்லது தேதி தேடுங்கள்...'
                  : 'Search festival or date...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _chip('all', isTamil ? 'அனைத்தும்' : 'All'),
              _chip('govt', isTamil ? 'அரசு / வங்கி' : 'Govt & Bank'),
              _chip('hindu', isTamil ? 'இந்து' : 'Hindu'),
              _chip('muslim', isTamil ? 'இஸ்லாம்' : 'Muslim'),
              _chip('christian', isTamil ? 'கிறிஸ்தவம்' : 'Christian'),
              _chip('cultural', isTamil ? 'கலாச்சாரம்' : 'Cultural'),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    isTamil ? 'பொருத்தமான விழாக்கள் இல்லை' : 'No matching festivals found',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length + (filtered.length > 4 ? 1 : 0),
                  itemBuilder: (context, idx) {
                    // Place Native Ad cleanly after 4th festival item
                    if (filtered.length > 4 && idx == 4) {
                      return const NativeAdCard();
                    }
                    final itemIndex =
                        (filtered.length > 4 && idx > 4) ? idx - 1 : idx;
                    final ev = filtered[itemIndex];
                    final td = CalendarService.instance
                        .getTamilDate(ev.date, widget.appState.currentCity);
                    final daysAway = ev.date
                        .difference(
                          DateTime(
                            DateTime.now().year,
                            DateTime.now().month,
                            DateTime.now().day,
                          ),
                        )
                        .inDays;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: ev.isGovernmentHoliday
                                    ? AppTheme.holidayRed.withValues(alpha: 0.12)
                                    : AppTheme.templeGold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '${ev.date.day}',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: ev.isGovernmentHoliday
                                          ? AppTheme.holidayRed
                                          : AppTheme.templeMaroon,
                                    ),
                                  ),
                                  Text(
                                    DateFormatters.formatGregorianShort(
                                      ev.date,
                                      isTamil,
                                    ).split(' ')[1],
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ev.displayName(isTamil),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (daysAway >= 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.auspiciousGreen
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            daysAway == 0
                                                ? s.todayLabel
                                                : daysAway == 1
                                                    ? s.tomorrowLabel
                                                    : '$daysAway ${s.daysLeft}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.auspiciousGreen,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isTamil
                                        ? '${td.tamilMonthTa} ${td.tamilDay} • ${ev.descriptionTa}'
                                        : '${td.tamilMonthEn} ${td.tamilDay} • ${ev.descriptionEn}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (ev.isGovernmentHoliday)
                                        _tag(
                                          s.govtHoliday,
                                          AppTheme.holidayRed,
                                        ),
                                      if (ev.isProvisional)
                                        _tag(
                                          s.provisionalNotice,
                                          Colors.orange.shade800,
                                        ),
                                      _tag(ev.sourceReference, Colors.blueGrey),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        const AdBannerWidget(),
      ],
    );
  }

  Widget _chip(String value, String label) {
    final selected = _selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedFilter = value),
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
