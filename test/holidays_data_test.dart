import 'package:flutter_test/flutter_test.dart';
import 'package:namma_tamil_calendar/data/datasets/festivals_2027_data.dart';
import 'package:namma_tamil_calendar/data/datasets/holidays_2027_data.dart';
import 'package:namma_tamil_calendar/data/datasets/rasi_palan_data.dart';
import 'package:namma_tamil_calendar/models/festival_event.dart';

void main() {
  test('2027 official holiday dataset contains key TN Govt Gazette dates', () {
    final byDate = {
      for (final h in Holidays2027Data.holidays) h.dateIso: h,
    };

    expect(byDate.containsKey('2027-01-15'), isTrue); // Pongal
    expect(byDate.containsKey('2027-01-26'), isTrue); // Republic Day
    expect(byDate.containsKey('2027-04-14'), isTrue); // Tamil New Year
    expect(byDate.containsKey('2027-08-15'), isTrue); // Independence Day
    expect(byDate.containsKey('2027-10-28'), isTrue); // Deepavali
    expect(byDate.containsKey('2027-12-25'), isTrue); // Christmas

    // April 1 Bank Closing must NOT be marked as a govt public holiday
    final bankClosing = byDate['2027-04-01']!;
    expect(bankClosing.category, EventCategory.bank);
    expect(bankClosing.isGovernmentHoliday, isFalse);

    // Muslim holidays should be marked provisional (moon sighting)
    expect(byDate['2027-03-10']!.isProvisional, isTrue);
    expect(byDate['2027-05-17']!.isProvisional, isTrue);
  });

  test('Multi-faith 2027 festivals include Hindu, Muslim, Christian & Cultural', () {
    final categories =
        Festivals2027Data.festivals.map((e) => e.category).toSet();
    expect(categories.contains(EventCategory.hindu), isTrue);
    expect(categories.contains(EventCategory.muslim), isTrue);
    expect(categories.contains(EventCategory.christian), isTrue);
    expect(categories.contains(EventCategory.cultural), isTrue);
  });

  test('All 12 Rasi Palan entries are bilingual and complete', () {
    expect(RasiPalanData.entries.length, 12);
    for (final r in RasiPalanData.entries) {
      expect(r.rasiTa, isNotEmpty);
      expect(r.rasiEn, isNotEmpty);
      expect(r.careerTa, isNotEmpty);
      expect(r.careerEn, isNotEmpty);
    }
  });
}
