import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/constants/tamil_constants.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/calendar_day.dart';
import '../../services/calendar_service.dart';
import '../../services/share_export_service.dart';
import '../../shared/widgets/ad_banner_widget.dart';
import 'day_detail_sheet.dart';

class MonthlyCalendarScreen extends StatelessWidget {
  final AppState appState;
  final VoidCallback onOpenPanchangam;

  const MonthlyCalendarScreen({
    super.key,
    required this.appState,
    required this.onOpenPanchangam,
  });

  @override
  Widget build(BuildContext context) {
    final isTamil = appState.isTamil;
    final s = AppStrings(isTamil);
    final year = appState.calendarYear;
    final month = appState.calendarMonth;
    final monthEvents = appState.eventsForMonth(year, month);
    final days = CalendarService.instance.buildMonthDays(
      year: year,
      month: month,
      city: appState.currentCity,
      monthEvents: monthEvents,
    );

    final firstWeekdayOffset = DateTime(year, month, 1).weekday % 7; // 0=Sun
    final totalCells = firstWeekdayOffset + days.length;
    final gridRows = (totalCells / 7).ceil();

    final firstTamilMonth = isTamil
        ? days.first.tamilDate.tamilMonthTa
        : days.first.tamilDate.tamilMonthEn;
    final lastTamilMonth = isTamil
        ? days.last.tamilDate.tamilMonthTa
        : days.last.tamilDate.tamilMonthEn;
    final tamilMonthSpan = firstTamilMonth == lastTamilMonth
        ? firstTamilMonth
        : '$firstTamilMonth - $lastTamilMonth';
    final tamilYearLabel = isTamil
        ? days.first.tamilDate.tamilYearTa
        : days.first.tamilDate.tamilYearEn;

    final gregorianTitle = isTamil
        ? '${TamilConstants.gregorianMonthsTa[month - 1]} - $year'
        : '${TamilConstants.gregorianMonthsEn[month - 1]} $year';

    final amavasaiDays = days.where((d) => d.isAmavasai).toList();
    final pournamiDays = days.where((d) => d.isPournami).toList();
    final pradoshamDays = days.where((d) => d.isPradosham).toList();
    final ekadashiDays = days.where((d) => d.isEkadashi).toList();
    final krithigaiDays = days.where((d) => d.isKrithigai).toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
            children: [
              // Month & Year Header Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [AppTheme.templeMaroon, Color(0xFFB73232)],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: appState.previousMonth,
                      icon: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    gregorianTitle,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              PopupMenuButton<int>(
                                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                                onSelected: (y) => appState.setCalendarMonthYear(y, month),
                                itemBuilder: (_) => [2026, 2027, 2028, 2029, 2030]
                                    .map((y) => PopupMenuItem(value: y, child: Text('$y')))
                                    .toList(),
                              ),
                            ],
                          ),
                          Text(
                            '$tamilYearLabel • $tamilMonthSpan',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'PDF',
                      onPressed: () {
                        ShareExportService.instance.exportMonthlyCalendarPdf(
                          year: year,
                          month: month,
                          days: days,
                          monthEvents: monthEvents,
                          city: appState.currentCity,
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                    ),
                    IconButton(
                      onPressed: appState.nextMonth,
                      icon: const Icon(Icons.chevron_right, color: Colors.white, size: 28),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Weekday strip
              Row(
                children: List.generate(7, (i) {
                  final label = isTamil
                      ? TamilConstants.weekdaysShortTa[i]
                      : TamilConstants.weekdaysShortEn[i];
                  return Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: i == 0 ? AppTheme.holidayRed : null,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              // Monthly Calendar Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: gridRows * 7,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemBuilder: (context, index) {
                  final dayIdx = index - firstWeekdayOffset;
                  if (dayIdx < 0 || dayIdx >= days.length) {
                    return const SizedBox.shrink();
                  }
                  final cellDay = days[dayIdx];
                  return _buildDateCell(context, cellDay, monthEvents, isTamil);
                },
              ),
              const SizedBox(height: 12),
              // Legend row
              Wrap(
                spacing: 12,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  _legendDot(AppTheme.holidayRed, s.govtHoliday),
                  _legendDot(Colors.indigo, isTamil ? 'அமாவாசை' : 'Amavasai'),
                  _legendDot(Colors.orange.shade800, isTamil ? 'பௌர்ணமி' : 'Pournami'),
                  _legendDot(AppTheme.auspiciousGreen, isTamil ? 'முகூர்த்தம்' : 'Muhurtham'),
                ],
              ),
              const SizedBox(height: 14),
              // Special Fasting Days Summary Card (Viratha Thinangal)
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: const BoxDecoration(
                        color: AppTheme.auspiciousGreen,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                      ),
                      child: Text(
                        isTamil ? 'விரத & சிறப்பு தினங்கள்' : 'Fasting & Special Days',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    _specialRow(
                      context,
                      Icons.brightness_2,
                      Colors.indigo,
                      isTamil ? 'அமாவாசை' : 'Amavasai',
                      amavasaiDays,
                      isTamil,
                    ),
                    const Divider(height: 1),
                    _specialRow(
                      context,
                      Icons.circle_outlined,
                      Colors.orange.shade800,
                      isTamil ? 'பௌர்ணமி' : 'Pournami',
                      pournamiDays,
                      isTamil,
                    ),
                    const Divider(height: 1),
                    _specialRow(
                      context,
                      Icons.temple_hindu,
                      Colors.teal,
                      isTamil ? 'பிரதோஷம்' : 'Pradosham',
                      pradoshamDays,
                      isTamil,
                    ),
                    const Divider(height: 1),
                    _specialRow(
                      context,
                      Icons.auto_awesome,
                      Colors.deepPurple,
                      isTamil ? 'ஏகாதசி' : 'Ekadashi',
                      ekadashiDays,
                      isTamil,
                    ),
                    const Divider(height: 1),
                    _specialRow(
                      context,
                      Icons.star,
                      Colors.amber.shade800,
                      isTamil ? 'கிருத்திகை' : 'Krithigai',
                      krithigaiDays,
                      isTamil,
                    ),
                  ],
                ),
              ),
              if (monthEvents.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.festivalsHolidays,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        ...monthEvents.map(
                          (ev) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: ev.isGovernmentHoliday
                                  ? AppTheme.holidayRed
                                  : AppTheme.templeGold,
                              child: Text(
                                '${ev.date.day}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              ev.displayName(isTamil),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: ev.isProvisional
                                ? Text(
                                    s.provisionalNotice,
                                    style: TextStyle(
                                      color: Colors.orange.shade800,
                                      fontSize: 11,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const AdBannerWidget(),
      ],
    );
  }

  Widget _buildDateCell(
    BuildContext context,
    CalendarDay cellDay,
    List<dynamic> monthEvents,
    bool isTamil,
  ) {
    final d = cellDay.gregorianDate;
    final iso = DateFormatters.toIsoDate(d);
    final isToday = DateFormatters.toIsoDate(DateTime.now()) == iso;
    final isSelected = DateFormatters.toIsoDate(appState.selectedDate) == iso;
    final hasFestival = appState.eventsForDate(d).isNotEmpty;
    final isRed = cellDay.isSunday || cellDay.isGovernmentHoliday;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        appState.selectDate(d);
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => DayDetailSheet(
            appState: appState,
            calendarDay: cellDay,
            onOpenFullPanchangam: onOpenPanchangam,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: cellDay.isGovernmentHoliday
              ? AppTheme.holidayRed.withValues(alpha: 0.13)
              : isSelected
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.14)
                  : Theme.of(context).cardTheme.color,
          border: Border.all(
            color: isToday
                ? AppTheme.templeGold
                : isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.withValues(alpha: 0.25),
            width: isToday || isSelected ? 1.8 : 0.8,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (cellDay.isAmavasai)
                  const Icon(Icons.brightness_2, size: 9, color: Colors.indigo)
                else if (cellDay.isPournami)
                  Icon(Icons.circle_outlined, size: 9, color: Colors.orange.shade800)
                else
                  const SizedBox(width: 9),
                Text(
                  '${cellDay.tamilDate.tamilDay}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${d.day}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isRed ? AppTheme.holidayRed : null,
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasFestival)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: const BoxDecoration(
                      color: AppTheme.templeGold,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (cellDay.isMuhurtham)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: const BoxDecoration(
                      color: AppTheme.auspiciousGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (cellDay.isPradosham || cellDay.isEkadashi)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: const BoxDecoration(
                      color: Colors.deepPurple,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _specialRow(
    BuildContext context,
    IconData icon,
    Color color,
    String title,
    List<CalendarDay> matches,
    bool isTamil,
  ) {
    final text = matches.isEmpty
        ? (isTamil ? 'இந்த மாதத்தில் இல்லை' : 'None this month')
        : matches.map((m) {
            final wd = isTamil
                ? TamilConstants.weekdaysShortTa[m.gregorianDate.weekday % 7]
                : TamilConstants.weekdaysShortEn[m.gregorianDate.weekday % 7];
            return '${m.gregorianDate.day} ($wd)';
          }).join(', ');

    return ListTile(
      dense: true,
      leading: Icon(icon, color: color, size: 20),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 165),
        child: Text(
          text,
          textAlign: TextAlign.end,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }
}
