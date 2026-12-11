import 'package:flutter_test/flutter_test.dart';
import 'package:namma_tamil_calendar/core/constants/cities_data.dart';
import 'package:namma_tamil_calendar/services/panchangam_engine/drik_panchangam_engine.dart';

void main() {
  final chennai = CitiesData.findById('chennai');
  final london = CitiesData.findById('london');

  group('DrikPanchangamEngine Tamil Date & Year Transitions', () {
    test('Jan 1, 2027 is in Parabhava Tamil Year (Margazhi)', () {
      final td = DrikPanchangamEngine.getTamilDate(DateTime(2027, 1, 1), chennai);
      expect(td.tamilYearEn, 'Parabhava');
      expect(td.tamilYearTa, 'பராபவ');
      expect(td.tamilMonthEn, 'Margazhi');
      expect(td.thiruvalluvarYear, 2057);
    });

    test('Jan 15, 2027 is Thai 1 (Pongal) and begins Thiruvalluvar 2058', () {
      final td = DrikPanchangamEngine.getTamilDate(DateTime(2027, 1, 15), chennai);
      expect(td.tamilMonthEn, 'Thai');
      expect(td.tamilDay, 1);
      expect(td.thiruvalluvarYear, 2058);
      expect(td.ayanamEn, 'Uttarayanam');
    });

    test('Apr 14, 2027 transitions to Plavanga Year Chithirai 1', () {
      final before =
          DrikPanchangamEngine.getTamilDate(DateTime(2027, 4, 13), chennai);
      expect(before.tamilYearEn, 'Parabhava');
      expect(before.tamilMonthEn, 'Panguni');

      final newYear =
          DrikPanchangamEngine.getTamilDate(DateTime(2027, 4, 14), chennai);
      expect(newYear.tamilYearEn, 'Plavanga');
      expect(newYear.tamilYearTa, 'பிலவங்க');
      expect(newYear.tamilMonthEn, 'Chithirai');
      expect(newYear.tamilDay, 1);

      final dec2027 =
          DrikPanchangamEngine.getTamilDate(DateTime(2027, 12, 25), chennai);
      expect(dec2027.tamilYearEn, 'Plavanga');
      expect(dec2027.tamilMonthEn, 'Margazhi');
      expect(dec2027.thiruvalluvarYear, 2058);
    });

    test('Year-independent engine works cleanly for 2028+', () {
      final y2028 =
          DrikPanchangamEngine.getTamilDate(DateTime(2028, 4, 14), chennai);
      expect(y2028.tamilYearEn, 'Keelaka');
      expect(y2028.thiruvalluvarYear, 2059);
    });
  });

  group('Location-Specific Panchangam Timings', () {
    test('Chennai and London have distinct sunrise/sunset & Rahu Kalam', () {
      final date = DateTime(2027, 6, 21);
      final pChennai = DrikPanchangamEngine.calculatePanchangam(
        date: date,
        city: chennai,
      );
      final pLondon = DrikPanchangamEngine.calculatePanchangam(
        date: date,
        city: london,
      );

      expect(pChennai.sunrise, isNot(equals(pLondon.sunrise)));
      expect(pChennai.rahuKalam, isNot(equals(pLondon.rahuKalam)));
      expect(pChennai.tithiEn, isNotEmpty);
      expect(pChennai.nakshatramEn, isNotEmpty);
    });

    test('Thai Poosam Jan 22, 2027 is around Pournami', () {
      final p = DrikPanchangamEngine.calculatePanchangam(
        date: DateTime(2027, 1, 22),
        city: chennai,
      );
      expect(p.isPournami, isTrue);
    });
  });
}
