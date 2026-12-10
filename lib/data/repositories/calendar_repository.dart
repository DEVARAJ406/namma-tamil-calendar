import '../../models/festival_event.dart';
import '../../models/user_reminder.dart';
import '../database/db_helper.dart';
import '../datasets/festivals_2027_data.dart';
import '../datasets/holidays_2027_data.dart';

class CalendarRepository {
  CalendarRepository._();
  static final CalendarRepository instance = CalendarRepository._();

  Future<List<FestivalEvent>> loadAllEvents() async {
    try {
      final dbEvents = await DbHelper.instance.getAllEvents();
      if (dbEvents.isNotEmpty) return dbEvents;
    } catch (_) {
      // Fallback for test environments without sqflite platform channel
    }
    final combined = <FestivalEvent>[
      ...Holidays2027Data.holidays,
      ...Festivals2027Data.festivals,
    ]..sort((a, b) => a.dateIso.compareTo(b.dateIso));
    return combined;
  }

  Future<List<UserReminder>> loadReminders() async {
    try {
      return await DbHelper.instance.getReminders();
    } catch (_) {
      return [];
    }
  }

  Future<UserReminder> saveReminder(UserReminder reminder) async {
    if (reminder.id == null) {
      final id = await DbHelper.instance.insertReminder(reminder);
      return reminder.copyWith(id: id);
    }
    await DbHelper.instance.updateReminder(reminder);
    return reminder;
  }

  Future<void> removeReminder(int id) async {
    await DbHelper.instance.deleteReminder(id);
  }

  Future<Set<String>> loadFavouriteDates() async {
    try {
      return await DbHelper.instance.getFavouriteDates();
    } catch (_) {
      return {};
    }
  }

  Future<void> toggleFavouriteDate(String dateIso, String label) async {
    await DbHelper.instance.toggleFavouriteDate(dateIso, label);
  }
}
