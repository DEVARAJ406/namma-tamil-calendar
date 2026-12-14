import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/cities_data.dart';
import '../core/utils/date_formatters.dart';
import '../data/repositories/calendar_repository.dart';
import '../models/city_location.dart';
import '../models/festival_event.dart';
import '../models/panchangam_info.dart';
import '../models/user_reminder.dart';
import '../services/calendar_service.dart';
import '../services/notification_service.dart';
import '../services/sync_service.dart';

class AppState extends ChangeNotifier {
  static const _kIsTamil = 'pref_is_tamil';
  static const _kThemeMode = 'pref_theme_mode';
  static const _kCityId = 'pref_city_id';
  static const _kCityChosen = 'pref_city_chosen';
  static const _kFontScale = 'pref_font_scale';
  static const _kRasiIndex = 'pref_rasi_index';
  static const _kFestivalAlerts = 'pref_festival_alerts';

  bool isTamil = true;
  ThemeMode themeMode = ThemeMode.light;
  String selectedCityId = 'chennai';
  bool hasUserChosenCity = false;
  double fontScale = 1.0;
  int selectedRasiIndex = 0;
  bool festivalAlertsEnabled = true;

  DateTime selectedDate = DateTime.now();
  int calendarYear = DateTime.now().year < 2027 ? 2027 : DateTime.now().year;
  int calendarMonth = DateTime.now().year < 2027 ? 1 : DateTime.now().month;

  List<FestivalEvent> events = [];
  List<UserReminder> reminders = [];
  Set<String> favouriteDates = {};
  bool isLoading = true;
  Timer? _festivalScheduleTimer;

  CityLocation get currentCity => CitiesData.findById(selectedCityId);

  @override
  void dispose() {
    _festivalScheduleTimer?.cancel();
    super.dispose();
  }

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      isTamil = prefs.getBool(_kIsTamil) ?? true;
      final themeIdx = prefs.getInt(_kThemeMode) ?? ThemeMode.light.index;
      themeMode = ThemeMode.values[themeIdx.clamp(0, 2)];
      selectedCityId = prefs.getString(_kCityId) ?? 'chennai';
      hasUserChosenCity = prefs.getBool(_kCityChosen) ?? false;
      fontScale = prefs.getDouble(_kFontScale) ?? 1.0;
      selectedRasiIndex = prefs.getInt(_kRasiIndex) ?? 0;
      festivalAlertsEnabled = prefs.getBool(_kFestivalAlerts) ?? true;
    } catch (_) {}

    events = await CalendarRepository.instance.loadAllEvents();
    reminders = await CalendarRepository.instance.loadReminders();
    favouriteDates = await CalendarRepository.instance.loadFavouriteDates();
    isLoading = false;
    notifyListeners();

    // Schedule upcoming festival alerts in background without blocking UI
    _festivalScheduleTimer?.cancel();
    _festivalScheduleTimer = Timer(const Duration(seconds: 2), () {
      NotificationService.instance.scheduleUpcomingFestivalAlerts(
        events: events,
        enabled: festivalAlertsEnabled,
        isTamil: isTamil,
      );
    });
  }

  Future<void> toggleLanguage() async {
    isTamil = !isTamil;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kIsTamil, isTamil);
    } catch (_) {}
  }

  Future<void> setLanguage(bool tamil) async {
    if (isTamil == tamil) return;
    isTamil = tamil;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kIsTamil, isTamil);
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kThemeMode, mode.index);
    } catch (_) {}
  }

  Future<void> toggleLightDarkTheme() async {
    final next =
        themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setCity(String cityId) async {
    selectedCityId = cityId;
    hasUserChosenCity = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kCityId, cityId);
      await prefs.setBool(_kCityChosen, true);
    } catch (_) {}
  }

  Future<void> setFontScale(double scale) async {
    fontScale = scale.clamp(0.85, 1.3);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_kFontScale, fontScale);
    } catch (_) {}
  }

  Future<void> setSelectedRasi(int index) async {
    selectedRasiIndex = index % 12;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kRasiIndex, selectedRasiIndex);
    } catch (_) {}
  }

  Future<void> setFestivalAlertsEnabled(bool enabled) async {
    festivalAlertsEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kFestivalAlerts, enabled);
    } catch (_) {}
    await NotificationService.instance.scheduleUpcomingFestivalAlerts(
      events: events,
      enabled: enabled,
      isTamil: isTamil,
    );
  }

  void setCalendarMonthYear(int year, int month) {
    calendarYear = year;
    calendarMonth = month;
    notifyListeners();
  }

  void previousMonth() {
    if (calendarMonth == 1) {
      calendarYear -= 1;
      calendarMonth = 12;
    } else {
      calendarMonth -= 1;
    }
    notifyListeners();
  }

  void nextMonth() {
    if (calendarMonth == 12) {
      calendarYear += 1;
      calendarMonth = 1;
    } else {
      calendarMonth += 1;
    }
    notifyListeners();
  }

  void selectDate(DateTime date) {
    selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  PanchangamInfo panchangamFor(DateTime date) {
    return CalendarService.instance.getPanchangam(
      date,
      currentCity,
      isTamil: isTamil,
    );
  }

  List<FestivalEvent> eventsForDate(DateTime date) {
    final iso = DateFormatters.toIsoDate(date);
    return events.where((e) => e.dateIso == iso).toList();
  }

  List<FestivalEvent> eventsForMonth(int year, int month) {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    return events.where((e) => e.dateIso.startsWith(prefix)).toList();
  }

  List<FestivalEvent> upcomingEvents({int limit = 5}) {
    final todayIso = DateFormatters.toIsoDate(DateTime.now());
    return events
        .where((e) => e.dateIso.compareTo(todayIso) >= 0)
        .take(limit)
        .toList();
  }

  Future<void> addOrUpdateReminder(UserReminder reminder) async {
    await NotificationService.instance.requestPermissions();
    final saved = await CalendarRepository.instance.saveReminder(reminder);
    await NotificationService.instance.scheduleReminder(saved);
    reminders = await CalendarRepository.instance.loadReminders();
    notifyListeners();
  }

  Future<void> deleteReminder(int id) async {
    await NotificationService.instance.cancelNotification(id);
    await CalendarRepository.instance.removeReminder(id);
    reminders = await CalendarRepository.instance.loadReminders();
    notifyListeners();
  }

  Future<void> toggleReminderEnabled(UserReminder reminder) async {
    final updated = reminder.copyWith(isEnabled: !reminder.isEnabled);
    await addOrUpdateReminder(updated);
  }

  Future<void> toggleFavourite(DateTime date, String label) async {
    final iso = DateFormatters.toIsoDate(date);
    await CalendarRepository.instance.toggleFavouriteDate(iso, label);
    favouriteDates = await CalendarRepository.instance.loadFavouriteDates();
    notifyListeners();
  }

  Future<SyncResult> syncRemoteContent() async {
    final result = await SyncService.instance.checkForUpdates();
    if (result.updated) {
      events = await CalendarRepository.instance.loadAllEvents();
      notifyListeners();
    }
    return result;
  }
}
