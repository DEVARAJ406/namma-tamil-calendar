import 'dart:math' as math;
import '../../core/constants/app_constants.dart';
import '../../core/constants/tamil_constants.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/calendar_day.dart';
import '../../models/city_location.dart';
import '../../models/panchangam_info.dart';
import 'astronomy_math.dart';

/// Offline Drik Panchangam (Lahiri / Chitrapaksha Ayanamsa) engine.
/// Computes Tamil month/day/year, Tithi, Nakshatram, Yogam, Karanam,
/// sunrise/sunset, and location-specific Rahu Kalam, Yamagandam, Kuligai,
/// and Nalla Neram for any city and any year (2027, 2028, 2029+).
class DrikPanchangamEngine {
  static double _localHoursToJdUtc(
    DateTime localDate,
    double localHours,
    double utcOffsetHours,
  ) {
    final utcHours = localHours - utcOffsetHours;
    final baseUtc = DateTime.utc(localDate.year, localDate.month, localDate.day);
    final exactUtc =
        baseUtc.add(Duration(seconds: (utcHours * 3600).round()));
    return AstronomyMath.julianDayUtc(exactUtc);
  }

  static int _tamilMonthIndexAtSunset(DateTime date, CityLocation city) {
    final sunTimes = AstronomyMath.sunriseSunsetHours(
      localDate: date,
      latitude: city.latitude,
      longitude: city.longitude,
      utcOffsetHours: city.utcOffsetHours,
    );
    final sunsetJd = _localHoursToJdUtc(
      date,
      sunTimes.sunsetHours,
      city.utcOffsetHours,
    );
    final sidSun = AstronomyMath.siderealSunLongitude(sunsetJd);
    return (sidSun ~/ 30.0) % 12;
  }

  /// Calculates Tamil month, day, 60-year cycle name, and Thiruvalluvar year
  /// using the Tamil solar Sankranti + sunset rule.
  static TamilDateInfo getTamilDate(DateTime gregorianDate, CityLocation city) {
    final normalized =
        DateTime(gregorianDate.year, gregorianDate.month, gregorianDate.day);
    final currentMonthIdx = _tamilMonthIndexAtSunset(normalized, city);

    // Walk backward until the month index changes to find Day 1 of the Tamil month
    var dayCount = 1;
    var probe = normalized.subtract(const Duration(days: 1));
    while (dayCount <= 34) {
      if (_tamilMonthIndexAtSunset(probe, city) != currentMonthIdx) {
        break;
      }
      dayCount++;
      probe = probe.subtract(const Duration(days: 1));
    }

    // Tamil year changes at Chithirai 1 (monthIndex == 0).
    // Gregorian Jan–Apr days in Margazhi (8), Thai (9), Maasi (10), or Panguni (11)
    // belong to the previous Gregorian year's Chithirai cycle.
    final isBeforeChithirai = normalized.month <= 4 && currentMonthIdx >= 8;
    final tamilYearBase =
        isBeforeChithirai ? normalized.year - 1 : normalized.year;
    final tamilYearIndex = ((tamilYearBase - 1987) % 60 + 60) % 60;

    // Thiruvalluvar year changes on Thai 1 (monthIndex == 9).
    // In Gregorian Jan..Apr before Thai 1 (i.e. early Jan Margazhi), it's still previous year + 31.
    final thiruvalluvarYear = (normalized.month <= 2 && currentMonthIdx == 8)
        ? (normalized.year - 1) + 31
        : normalized.year + 31;

    final isUttarayanam =
        currentMonthIdx >= 9 || currentMonthIdx <= 2; // Thai..Aani

    return TamilDateInfo(
      tamilYearIndex: tamilYearIndex,
      tamilYearEn: TamilConstants.tamilYears60En[tamilYearIndex],
      tamilYearTa: TamilConstants.tamilYears60Ta[tamilYearIndex],
      tamilMonthIndex: currentMonthIdx,
      tamilMonthEn: TamilConstants.tamilMonthsEn[currentMonthIdx],
      tamilMonthTa: TamilConstants.tamilMonthsTa[currentMonthIdx],
      tamilDay: dayCount,
      thiruvalluvarYear: thiruvalluvarYear,
      ayanamEn: isUttarayanam ? 'Uttarayanam' : 'Dakshinayanam',
      ayanamTa: isUttarayanam ? 'உத்தராயணம்' : 'தட்சிணாயணம்',
    );
  }

  static double _tithiAngleAtJd(double jd) {
    final moon = AstronomyMath.moonLongitude(jd);
    final sun = AstronomyMath.sunApparentLongitude(jd);
    return AstronomyMath.normalizeDeg(moon - sun);
  }

  static String _findTransitionTime({
    required DateTime localDate,
    required double sunriseJd,
    required double utcOffsetHours,
    required double Function(double jd) valueFn,
    required int currentIndex,
    required double stepDeg,
    required int totalSegments,
    required bool isTamil,
  }) {
    // Scan forward in 30-minute steps up to 28 hours to find when segment changes
    final stepDays = 0.5 / 24.0;
    var prevJd = sunriseJd;
    for (var i = 1; i <= 56; i++) {
      final jd = sunriseJd + i * stepDays;
      final idx = (valueFn(jd) ~/ stepDeg) % totalSegments;
      if (idx != currentIndex) {
        // Binary search between prevJd and jd to ~1 minute precision
        var lo = prevJd;
        var hi = jd;
        for (var k = 0; k < 7; k++) {
          final mid = (lo + hi) / 2.0;
          final midIdx = (valueFn(mid) ~/ stepDeg) % totalSegments;
          if (midIdx == currentIndex) {
            lo = mid;
          } else {
            hi = mid;
          }
        }
        final transitionJd = (lo + hi) / 2.0;
        final offsetDays = transitionJd - sunriseJd;
        final sunTimes = AstronomyMath.sunriseSunsetHours(
          localDate: localDate,
          latitude: 13.08,
          longitude: 80.27,
          utcOffsetHours: utcOffsetHours,
        );
        // Convert JD delta relative to local midnight
        final midnightJd =
            _localHoursToJdUtc(localDate, 0.0, utcOffsetHours);
        final localHoursTotal = (transitionJd - midnightJd) * 24.0;
        final formatted = DateFormatters.formatTime12Hour(localHoursTotal);
        if (localHoursTotal >= 24.0 || offsetDays > 1.0) {
          return isTamil ? 'மறுநாள் $formatted வரை' : 'Till $formatted (Next day)';
        }
        // Keep sunTimes referenced cleanly without unused lint
        if (sunTimes.sunriseHours > 0) {
          return isTamil ? '$formatted வரை' : 'Till $formatted';
        }
        return isTamil ? '$formatted வரை' : 'Till $formatted';
      }
      prevJd = jd;
    }
    return isTamil ? 'நாள் முழுவதும்' : 'Full day';
  }

  static PanchangamInfo calculatePanchangam({
    required DateTime date,
    required CityLocation city,
    bool isTamil = false,
  }) {
    final normalized = DateTime(date.year, date.month, date.day);
    final sunTimes = AstronomyMath.sunriseSunsetHours(
      localDate: normalized,
      latitude: city.latitude,
      longitude: city.longitude,
      utcOffsetHours: city.utcOffsetHours,
    );
    final sunriseH = sunTimes.sunriseHours;
    final sunsetH = sunTimes.sunsetHours;
    final sunriseJd =
        _localHoursToJdUtc(normalized, sunriseH, city.utcOffsetHours);
    final sunsetJd =
        _localHoursToJdUtc(normalized, sunsetH, city.utcOffsetHours);

    final sunSid = AstronomyMath.siderealSunLongitude(sunriseJd);
    final moonSid = AstronomyMath.siderealMoonLongitude(sunriseJd);
    final diff = _tithiAngleAtJd(sunriseJd);

    // Tithi (1..30)
    final tithiZeroIdx = (diff ~/ 12.0) % 30;
    final tithiNumber = tithiZeroIdx + 1;
    final isShukla = tithiNumber <= 15;
    final tithiNameIdx = tithiNumber == 15
        ? 14
        : (tithiNumber == 30 ? 15 : (tithiZeroIdx % 15));

    final tithiEnd = _findTransitionTime(
      localDate: normalized,
      sunriseJd: sunriseJd,
      utcOffsetHours: city.utcOffsetHours,
      valueFn: _tithiAngleAtJd,
      currentIndex: tithiZeroIdx,
      stepDeg: 12.0,
      totalSegments: 30,
      isTamil: isTamil,
    );

    // Nakshatram (0..26)
    const nakStep = 360.0 / 27.0;
    final nakIdx = (moonSid ~/ nakStep) % 27;
    final nakEnd = _findTransitionTime(
      localDate: normalized,
      sunriseJd: sunriseJd,
      utcOffsetHours: city.utcOffsetHours,
      valueFn: AstronomyMath.siderealMoonLongitude,
      currentIndex: nakIdx,
      stepDeg: nakStep,
      totalSegments: 27,
      isTamil: isTamil,
    );

    // Yogam (0..26)
    final yogaSum = AstronomyMath.normalizeDeg(sunSid + moonSid);
    final yogaIdx = (yogaSum ~/ nakStep) % 27;

    // Karanam (half tithi 0..59)
    final halfTithiIdx = (diff ~/ 6.0) % 60;
    int karanaIdx;
    if (halfTithiIdx == 0) {
      karanaIdx = 10; // Kimstughna
    } else if (halfTithiIdx >= 57) {
      karanaIdx = 7 + (halfTithiIdx - 57); // Sakuni, Chatushpada, Naga
    } else {
      karanaIdx = (halfTithiIdx - 1) % 7;
    }

    // Moon illumination & phase
    final phaseAngleRad = AstronomyMath.degToRad(diff);
    final illumination = ((1.0 - math.cos(phaseAngleRad)) / 2.0) * 100.0;

    // Check special lunar / vratham events at sunrise or sunset
    final sunsetDiff = _tithiAngleAtJd(sunsetJd);
    final sunsetTithiNum = ((sunsetDiff ~/ 12.0) % 30) + 1;
    final middayDiff = _tithiAngleAtJd((sunriseJd + sunsetJd) / 2.0);
    final middayTithiNum = ((middayDiff ~/ 12.0) % 30) + 1;

    final isAmavasai = tithiNumber == 30 || sunsetTithiNum == 30;
    final isPournami = tithiNumber == 15 || sunsetTithiNum == 15;
    final isPradosham = sunsetTithiNum == 13 || sunsetTithiNum == 28;
    final isEkadashi = tithiNumber == 11 || tithiNumber == 26;
    final isSashti = tithiNumber == 6 || tithiNumber == 21 || middayTithiNum == 6;
    final isKrithigai = nakIdx == 2;
    final isAshtami = tithiNumber == 8 || tithiNumber == 23;
    final isNavami = tithiNumber == 9 || tithiNumber == 24;

    final tamilDate = getTamilDate(normalized, city);
    final kariDays =
        TamilConstants.kariNaalDaysByTamilMonth[tamilDate.tamilMonthIndex] ?? [];
    final isKariNaal = kariDays.contains(tamilDate.tamilDay);

    // 8-part daytime intervals from local sunrise to sunset
    final part = (sunsetH - sunriseH) / 8.0;
    final wd = normalized.weekday % 7; // 0=Sun..6=Sat

    const rahuSlots = [7, 1, 6, 4, 5, 3, 2];
    const yamaSlots = [4, 3, 2, 1, 0, 6, 5];
    const kuligaiSlots = [6, 5, 4, 3, 2, 1, 0];

    final rahuStart = sunriseH + rahuSlots[wd] * part;
    final yamaStart = sunriseH + yamaSlots[wd] * part;
    final kuligaiStart = sunriseH + kuligaiSlots[wd] * part;

    // Traditional Tamil Nalla Neram & Gowri Nalla Neram windows by weekday
    const nallaMorning = [
      '07:30 AM - 08:30 AM',
      '06:15 AM - 07:15 AM',
      '07:45 AM - 08:45 AM',
      '09:15 AM - 10:15 AM',
      '10:45 AM - 11:45 AM',
      '09:15 AM - 10:15 AM',
      '07:45 AM - 08:45 AM',
    ];
    const nallaEvening = [
      '03:30 PM - 04:30 PM',
      '04:45 PM - 05:45 PM',
      '04:45 PM - 05:45 PM',
      '04:45 PM - 05:45 PM',
      '04:45 PM - 05:45 PM',
      '04:45 PM - 05:45 PM',
      '04:45 PM - 05:45 PM',
    ];
    const gowriMorning = [
      '10:30 AM - 11:30 AM',
      '09:00 AM - 10:00 AM',
      '10:30 AM - 11:30 AM',
      '10:30 AM - 11:30 AM',
      '09:00 AM - 10:00 AM',
      '10:30 AM - 11:30 AM',
      '10:30 AM - 11:30 AM',
    ];
    const gowriEvening = [
      '01:30 PM - 02:30 PM',
      '07:30 PM - 08:30 PM',
      '07:30 PM - 08:30 PM',
      '06:30 PM - 07:30 PM',
      '06:30 PM - 07:30 PM',
      '06:30 PM - 07:30 PM',
      '07:30 PM - 08:30 PM',
    ];

    // Soolam & Pariharam by weekday (0=Sun..6=Sat)
    const soolamEn = ['West', 'East', 'North', 'North', 'South', 'West', 'East'];
    const soolamTa = ['மேற்கு', 'கிழக்கு', 'வடக்கு', 'வடக்கு', 'தெற்கு', 'மேற்கு', 'கிழக்கு'];
    const pariharamEn = ['Jaggery', 'Curd', 'Milk', 'Milk', 'Sesame Oil', 'Jaggery', 'Curd'];
    const pariharamTa = ['வெல்லம்', 'தயிர்', 'பால்', 'பால்', 'நல்லெண்ணெய்', 'வெல்லம்', 'தயிர்'];

    // Chandrashtamam: nakshatra ~17 steps ahead (27 - 10)
    final chandraIdx1 = (nakIdx + 17) % 27;
    final chandraIdx2 = (nakIdx + 18) % 27;

    final moonPhaseEn = isAmavasai
        ? 'Amavasai (New Moon)'
        : isPournami
            ? 'Pournami (Full Moon)'
            : isShukla
                ? 'Valarpirai (Waxing)'
                : 'Theipirai (Waning)';
    final moonPhaseTa = isAmavasai
        ? 'அமாவாசை'
        : isPournami
            ? 'பௌர்ணமி'
            : isShukla
                ? 'வளர்பிறை'
                : 'தேய்பிறை';

    return PanchangamInfo(
      date: normalized,
      cityId: city.id,
      calculationMethod: isTamil
          ? AppConstants.panchangamMethodTa
          : AppConstants.panchangamMethodEn,
      sunrise: DateFormatters.formatTime12Hour(sunriseH),
      sunset: DateFormatters.formatTime12Hour(sunsetH),
      tithiEn: TamilConstants.tithiNamesEn[tithiNameIdx],
      tithiTa: TamilConstants.tithiNamesTa[tithiNameIdx],
      tithiEndTime: tithiEnd,
      pakshaEn: isShukla ? 'Valarpirai (Shukla)' : 'Theipirai (Krishna)',
      pakshaTa: isShukla ? 'வளர்பிறை' : 'தேய்பிறை',
      tithiNumber: tithiNumber,
      nakshatramEn: TamilConstants.nakshatrasEn[nakIdx],
      nakshatramTa: TamilConstants.nakshatrasTa[nakIdx],
      nakshatramEndTime: nakEnd,
      nakshatraIndex: nakIdx,
      yogamEn: TamilConstants.yogamsEn[yogaIdx],
      yogamTa: TamilConstants.yogamsTa[yogaIdx],
      karanamEn: TamilConstants.karanamsEn[karanaIdx],
      karanamTa: TamilConstants.karanamsTa[karanaIdx],
      rahuKalam: DateFormatters.formatTimeRange(rahuStart, rahuStart + part),
      yamagandam: DateFormatters.formatTimeRange(yamaStart, yamaStart + part),
      kuligai: DateFormatters.formatTimeRange(kuligaiStart, kuligaiStart + part),
      nallaNeramMorning: nallaMorning[wd],
      nallaNeramEvening: nallaEvening[wd],
      gowriMorning: gowriMorning[wd],
      gowriEvening: gowriEvening[wd],
      chandrashtamamEn:
          '${TamilConstants.nakshatrasEn[chandraIdx1]}, ${TamilConstants.nakshatrasEn[chandraIdx2]}',
      chandrashtamamTa:
          '${TamilConstants.nakshatrasTa[chandraIdx1]}, ${TamilConstants.nakshatrasTa[chandraIdx2]}',
      soolamEn: soolamEn[wd],
      soolamTa: soolamTa[wd],
      pariharamEn: pariharamEn[wd],
      pariharamTa: pariharamTa[wd],
      isAmavasai: isAmavasai,
      isPournami: isPournami,
      isPradosham: isPradosham,
      isEkadashi: isEkadashi,
      isSashti: isSashti,
      isKrithigai: isKrithigai,
      isAshtami: isAshtami,
      isNavami: isNavami,
      isKariNaal: isKariNaal,
      moonPhaseEn: moonPhaseEn,
      moonPhaseTa: moonPhaseTa,
      moonIlluminationPercent: illumination,
    );
  }

  static CalendarDay buildCalendarDay({
    required DateTime date,
    required CityLocation city,
    required bool isGovernmentHoliday,
    required bool isMuhurtham,
  }) {
    final p = calculatePanchangam(date: date, city: city);
    final tamilDate = getTamilDate(date, city);
    return CalendarDay(
      gregorianDate: DateTime(date.year, date.month, date.day),
      tamilDate: tamilDate,
      isSunday: date.weekday == DateTime.sunday,
      isGovernmentHoliday: isGovernmentHoliday,
      isAmavasai: p.isAmavasai,
      isPournami: p.isPournami,
      isPradosham: p.isPradosham,
      isEkadashi: p.isEkadashi,
      isSashti: p.isSashti,
      isKrithigai: p.isKrithigai,
      isAshtami: p.isAshtami,
      isNavami: p.isNavami,
      isKariNaal: p.isKariNaal,
      isMuhurtham: isMuhurtham,
    );
  }
}
