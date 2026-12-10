import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../data/datasets/muhurtham_2027_data.dart';
import '../../services/calendar_service.dart';

class MuhurthamScreen extends StatefulWidget {
  final AppState appState;
  const MuhurthamScreen({super.key, required this.appState});

  @override
  State<MuhurthamScreen> createState() => _MuhurthamScreenState();
}

class _MuhurthamScreenState extends State<MuhurthamScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final isTamil = widget.appState.isTamil;
    final s = AppStrings(isTamil);

    final list = Muhurtham2027Data.allDates.where((m) {
      if (_filter == 'All') return true;
      return m.category == _filter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(s.muhurtham)),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _chip('All', isTamil ? 'அனைத்தும்' : 'All'),
                _chip('Marriage', isTamil ? 'திருமணம்' : 'Marriage'),
                _chip('Housewarming', isTamil ? 'கிரகப்பிரவேசம்' : 'Housewarming'),
                _chip('Business', isTamil ? 'வணிகம்' : 'Business'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final m = list[index];
                final td = CalendarService.instance
                    .getTamilDate(m.date, widget.appState.currentCity);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppTheme.auspiciousGreen.withValues(alpha: 0.14),
                      child: const Icon(
                        Icons.verified,
                        color: AppTheme.auspiciousGreen,
                      ),
                    ),
                    title: Text(
                      DateFormatters.formatGregorianLong(m.date, isTamil),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          isTamil
                              ? '${td.tamilMonthTa} ${td.tamilDay} • ${m.pakshaTa} • ${m.lagnamTa}'
                              : '${td.tamilMonthEn} ${td.tamilDay} • ${m.pakshaEn} • ${m.lagnamEn}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${m.timing} — ${isTamil ? m.notesTa : m.notesEn}',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String val, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == val,
        onSelected: (_) => setState(() => _filter = val),
      ),
    );
  }
}
