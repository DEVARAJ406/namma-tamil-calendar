import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/festival_event.dart';
import '../models/user_reminder.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _reminderChannelId = 'namma_tamil_reminders';
  static const String _festivalChannelId = 'namma_tamil_festivals';

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _reminderChannelId,
        'Personal & Event Reminders',
        description: 'Offline reminders for birthdays, anniversaries & events',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );

    await androidImpl?.createNotificationChannel(
      const AndroidNotificationChannel(
        _festivalChannelId,
        'Festival & Daily Alerts',
        description: 'Tamil calendar festivals, holidays & daily Tamil date alerts',
        importance: Importance.defaultImportance,
        playSound: true,
      ),
    );

    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted =
        await androidImpl?.requestNotificationsPermission() ?? true;
    await androidImpl?.requestExactAlarmsPermission();
    return granted;
  }

  NotificationDetails _details({bool isPersonal = true}) {
    if (isPersonal) {
      return const NotificationDetails(
        android: AndroidNotificationDetails(
          _reminderChannelId,
          'Personal & Event Reminders',
          channelDescription:
              'Offline reminders for birthdays, anniversaries & events',
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _festivalChannelId,
        'Festival & Daily Alerts',
        channelDescription:
            'Tamil calendar festivals, holidays & daily Tamil date alerts',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        playSound: true,
      ),
    );
  }

  Future<void> scheduleReminder(UserReminder reminder) async {
    if (reminder.id == null) return;
    await init();
    if (!reminder.isEnabled) {
      await cancelNotification(reminder.id!);
      return;
    }

    var fireAt = reminder.dateTime.subtract(
      Duration(minutes: reminder.advanceMinutes),
    );
    final now = DateTime.now();

    if (fireAt.isBefore(now)) {
      if (reminder.repeat == ReminderRepeat.daily) {
        while (fireAt.isBefore(now)) {
          fireAt = fireAt.add(const Duration(days: 1));
        }
      } else if (reminder.repeat == ReminderRepeat.weekly) {
        while (fireAt.isBefore(now)) {
          fireAt = fireAt.add(const Duration(days: 7));
        }
      } else if (reminder.repeat == ReminderRepeat.monthly) {
        fireAt = DateTime(
          now.year,
          now.month + 1,
          fireAt.day,
          fireAt.hour,
          fireAt.minute,
        );
      } else if (reminder.repeat == ReminderRepeat.yearly) {
        fireAt = DateTime(
          now.year + 1,
          fireAt.month,
          fireAt.day,
          fireAt.hour,
          fireAt.minute,
        );
      } else {
        // One-time reminder in the past — skip scheduling
        return;
      }
    }

    final utcTarget = fireAt.toUtc();
    final tzTarget = tz.TZDateTime.utc(
      utcTarget.year,
      utcTarget.month,
      utcTarget.day,
      utcTarget.hour,
      utcTarget.minute,
      utcTarget.second,
    );

    DateTimeComponents? match;
    if (reminder.repeat == ReminderRepeat.daily) {
      match = DateTimeComponents.time;
    } else if (reminder.repeat == ReminderRepeat.weekly) {
      match = DateTimeComponents.dayOfWeekAndTime;
    } else if (reminder.repeat == ReminderRepeat.monthly) {
      match = DateTimeComponents.dayOfMonthAndTime;
    } else if (reminder.repeat == ReminderRepeat.yearly) {
      match = DateTimeComponents.dateAndTime;
    }

    final body = reminder.notes.trim().isEmpty
        ? 'Namma Tamil Calendar Reminder'
        : reminder.notes.trim();

    try {
      await _plugin.zonedSchedule(
        reminder.id!,
        reminder.title,
        body,
        tzTarget,
        _details(isPersonal: true),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: match,
      );
    } catch (_) {
      await _plugin.zonedSchedule(
        reminder.id!,
        reminder.title,
        body,
        tzTarget,
        _details(isPersonal: true),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: match,
      );
    }
  }

  /// Schedules alerts at 7:00 AM one day before upcoming festivals (next 12 items).
  Future<void> scheduleUpcomingFestivalAlerts({
    required List<FestivalEvent> events,
    required bool enabled,
    required bool isTamil,
  }) async {
    await init();
    const baseId = 70000;
    for (var i = 0; i < 20; i++) {
      await _plugin.cancel(baseId + i);
    }
    if (!enabled) return;

    final now = DateTime.now();
    final upcoming = events
        .where((e) => e.date.isAfter(now))
        .take(12)
        .toList();

    for (var i = 0; i < upcoming.length; i++) {
      final ev = upcoming[i];
      final alertLocal = DateTime(ev.date.year, ev.date.month, ev.date.day, 7, 0)
          .subtract(const Duration(days: 1));
      if (alertLocal.isBefore(now)) continue;

      final utcTarget = alertLocal.toUtc();
      final tzTarget = tz.TZDateTime.utc(
        utcTarget.year,
        utcTarget.month,
        utcTarget.day,
        utcTarget.hour,
        utcTarget.minute,
      );

      final title = isTamil
          ? 'நாளை: ${ev.nameTa}'
          : 'Tomorrow: ${ev.nameEn}';
      final body = ev.displayDescription(isTamil);

      try {
        await _plugin.zonedSchedule(
          baseId + i,
          title,
          body,
          tzTarget,
          _details(isPersonal: false),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {}
    }
  }

  Future<void> triggerTestNotification({required bool isTamil}) async {
    await init();
    await requestPermissions();
    await _plugin.show(
      999001,
      isTamil ? 'நம்ம தமிழ் காலண்டர்' : 'Namma Tamil Calendar',
      isTamil
          ? 'நினைவூட்டல் அறிவிப்பு சோதனை வெற்றிகரமாக செயல்படுகிறது!'
          : 'Offline reminder notification test succeeded!',
      _details(isPersonal: true),
    );
  }

  Future<void> cancelNotification(int id) async {
    await init();
    await _plugin.cancel(id);
  }
}
