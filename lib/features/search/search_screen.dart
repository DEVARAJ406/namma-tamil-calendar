import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/constants/tamil_constants.dart';
import '../../core/localization/app_strings.dart';
import '../../core/utils/date_formatters.dart';
import '../../services/calendar_service.dart';

class SearchScreen extends StatefulWidget {
  final AppState appState;
  final VoidCallback onOpenPanchangam;

  const SearchScreen({
    super.key,
    required this.appState,
    required this.onOpenPanchangam,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isTamil = widget.appState.isTamil;
    final s = AppStrings(isTamil);
    final q = _query.trim().toLowerCase();

    final matchingEvents = widget.appState.events.where((e) {
      if (q.isEmpty) return true;
      final td = CalendarService.instance
          .getTamilDate(e.date, widget.appState.currentCity);
      return e.nameEn.toLowerCase().contains(q) ||
          e.nameTa.toLowerCase().contains(q) ||
          e.dateIso.contains(q) ||
          td.tamilMonthEn.toLowerCase().contains(q) ||
          td.tamilMonthTa.toLowerCase().contains(q);
    }).toList();

    final matchingMonths = <int>[];
    for (var i = 0; i < 12; i++) {
      if (q.isNotEmpty &&
          (TamilConstants.tamilMonthsEn[i].toLowerCase().contains(q) ||
              TamilConstants.tamilMonthsTa[i].toLowerCase().contains(q))) {
        matchingMonths.add(i);
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.search)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: isTamil
                    ? 'தமிழ் மாதம், பண்டிகை, தேதி (எ.கா: தை, Pongal, 2027-04-14)'
                    : 'Search Tamil month, festival, or date (e.g. Thai, Pongal, 2027-04-14)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (matchingMonths.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: matchingMonths.map((idx) {
                  return Chip(
                    avatar: const Icon(Icons.calendar_month, size: 16),
                    label: Text(
                      '${TamilConstants.tamilMonthsTa[idx]} (${TamilConstants.tamilMonthsEn[idx]})',
                    ),
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: matchingEvents.length,
              itemBuilder: (context, index) {
                final ev = matchingEvents[index];
                final td = CalendarService.instance
                    .getTamilDate(ev.date, widget.appState.currentCity);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      ev.displayName(isTamil),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${DateFormatters.formatGregorianShort(ev.date, isTamil)} • ${isTamil ? td.tamilMonthTa : td.tamilMonthEn} ${td.tamilDay}',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      widget.appState.selectDate(ev.date);
                      Navigator.pop(context);
                      widget.onOpenPanchangam();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
