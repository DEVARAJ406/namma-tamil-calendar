class TamilDateInfo {
  final int tamilYearIndex; // 0..59 (Prabhava cycle)
  final String tamilYearEn;
  final String tamilYearTa;
  final int tamilMonthIndex; // 0 = Chithirai .. 11 = Panguni
  final String tamilMonthEn;
  final String tamilMonthTa;
  final int tamilDay; // 1..32
  final int thiruvalluvarYear;
  final String ayanamEn; // Uttarayanam / Dakshinayanam
  final String ayanamTa;

  const TamilDateInfo({
    required this.tamilYearIndex,
    required this.tamilYearEn,
    required this.tamilYearTa,
    required this.tamilMonthIndex,
    required this.tamilMonthEn,
    required this.tamilMonthTa,
    required this.tamilDay,
    required this.thiruvalluvarYear,
    required this.ayanamEn,
    required this.ayanamTa,
  });
}

class CalendarDay {
  final DateTime gregorianDate;
  final TamilDateInfo tamilDate;
  final bool isSunday;
  final bool isGovernmentHoliday;
  final bool isAmavasai;
  final bool isPournami;
  final bool isPradosham;
  final bool isEkadashi;
  final bool isSashti;
  final bool isKrithigai;
  final bool isAshtami;
  final bool isNavami;
  final bool isKariNaal;
  final bool isMuhurtham;

  const CalendarDay({
    required this.gregorianDate,
    required this.tamilDate,
    required this.isSunday,
    this.isGovernmentHoliday = false,
    this.isAmavasai = false,
    this.isPournami = false,
    this.isPradosham = false,
    this.isEkadashi = false,
    this.isSashti = false,
    this.isKrithigai = false,
    this.isAshtami = false,
    this.isNavami = false,
    this.isKariNaal = false,
    this.isMuhurtham = false,
  });
}
