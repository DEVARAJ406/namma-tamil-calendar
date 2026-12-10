import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/localization/app_strings.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/user_reminder.dart';
import 'add_reminder_sheet.dart';

class RemindersScreen extends StatelessWidget {
  final AppState appState;
  const RemindersScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final isTamil = appState.isTamil;
    final s = AppStrings(isTamil);
    final list = appState.reminders;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.reminders),
      ),
      // Strictly NO Ads on reminder screens to keep personal workflow distraction-free
      body: list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.noReminders,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isTamil
                          ? 'பிறந்தநாள், திருமண நாள், விரத நாட்கள் மற்றும் முக்கிய தேதிகளுக்கு ஆஃப்லைன் நினைவூட்டல்களை அமைக்கலாம்.'
                          : 'Set offline reminders for birthdays, anniversaries, fasting days, and important dates.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: Text(s.addReminder),
                      onPressed: () => _openAddSheet(context),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final r = list[index];
                final timeStr = TimeOfDay.fromDateTime(r.dateTime).format(context);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(r.colorValue).withValues(alpha: 0.15),
                      child: Icon(
                        _iconForCategory(r.category),
                        color: Color(r.colorValue),
                      ),
                    ),
                    title: Text(
                      r.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${DateFormatters.formatGregorianShort(r.dateTime, isTamil)} • $timeStr • ${r.repeat.name.toUpperCase()}',
                        ),
                        if (r.notes.isNotEmpty)
                          Text(
                            r.notes,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: r.isEnabled,
                          onChanged: (_) => appState.toggleReminderEnabled(r),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            if (r.id != null) {
                              appState.deleteReminder(r.id!);
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => AddReminderSheet(
                        appState: appState,
                        initialDate: r.dateTime,
                        existing: r,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context),
        icon: const Icon(Icons.add_alert),
        label: Text(s.addReminder),
      ),
    );
  }

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddReminderSheet(
        appState: appState,
        initialDate: appState.selectedDate,
      ),
    );
  }

  IconData _iconForCategory(ReminderCategory cat) {
    switch (cat) {
      case ReminderCategory.birthday:
        return Icons.cake_outlined;
      case ReminderCategory.anniversary:
        return Icons.favorite_outline;
      case ReminderCategory.festival:
        return Icons.celebration_outlined;
      case ReminderCategory.government:
        return Icons.account_balance_outlined;
      case ReminderCategory.personal:
        return Icons.event_note_outlined;
    }
  }
}
