import '../core/utils/date_formatters.dart';
import '../data/datasets/muhurtham_2027_data.dart';
import '../models/calendar_day.dart';
import '../models/city_location.dart';
import '../models/festival_event.dart';
import '../models/panchangam_info.dart';
import 'panchangam_engine/drik_panchangam_engine.dart';

class CalendarService {
  CalendarService._();
  static final CalendarService instance = CalendarService._();

  final Map<String, PanchangamInfo> _panchangamCache = {};

  PanchangamInfo getPanchangam(
    DateTime date,
    CityLocation city, {
    bool isTamil = false,
  }) {
    final key = '${DateFormatters.toIsoDate(date)}_${city.id}_$isTamil';
    return _panchangamCache.putIfAbsent(
      key,
      () => DrikPanchangamEngine.calculatePanchangam(
        date: date,
        city: city,
        isTamil: isTamil,
      ),
    );
  }

  TamilDateInfo getTamilDate(DateTime date, CityLocation city) {
    return DrikPanchangamEngine.getTamilDate(date, city);
  }

  List<CalendarDay> buildMonthDays({
    required int year,
    required int month,
    required CityLocation city,
    required List<FestivalEvent> monthEvents,
  }) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final govtDates = monthEvents
        .where((e) => e.isGovernmentHoliday)
        .map((e) => e.dateIso)
        .toSet();
    final muhurthamDates =
        Muhurtham2027Data.allDates.map((m) => m.dateIso).toSet();

    final list = <CalendarDay>[];
    for (var day = 1; day <= daysInMonth; day++) {
      final d = DateTime(year, month, day);
      final iso = DateFormatters.toIsoDate(d);
      list.add(
        DrikPanchangamEngine.buildCalendarDay(
          date: d,
          city: city,
          isGovernmentHoliday: govtDates.contains(iso),
          isMuhurtham: muhurthamDates.contains(iso),
        ),
      );
    }
    return list;
  }
}
