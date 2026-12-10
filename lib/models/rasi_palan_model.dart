class RasiPalanEntry {
  final int rasiIndex; // 0 = Mesham .. 11 = Meenam
  final String rasiEn;
  final String rasiTa;
  final String symbol;
  final String lordEn;
  final String lordTa;
  final String luckyColorEn;
  final String luckyColorTa;
  final int luckyNumber;
  final String careerEn;
  final String careerTa;
  final String moneyEn;
  final String moneyTa;
  final String familyEn;
  final String familyTa;
  final String healthEn;
  final String healthTa;
  final String weeklySummaryEn;
  final String weeklySummaryTa;
  final String monthlySummaryEn;
  final String monthlySummaryTa;

  const RasiPalanEntry({
    required this.rasiIndex,
    required this.rasiEn,
    required this.rasiTa,
    required this.symbol,
    required this.lordEn,
    required this.lordTa,
    required this.luckyColorEn,
    required this.luckyColorTa,
    required this.luckyNumber,
    required this.careerEn,
    required this.careerTa,
    required this.moneyEn,
    required this.moneyTa,
    required this.familyEn,
    required this.familyTa,
    required this.healthEn,
    required this.healthTa,
    required this.weeklySummaryEn,
    required this.weeklySummaryTa,
    required this.monthlySummaryEn,
    required this.monthlySummaryTa,
  });
}

class MuhurthamDate {
  final String dateIso;
  final String category; // Marriage, Housewarming, Vehicle, Business
  final String lagnamEn;
  final String lagnamTa;
  final String timing;
  final String pakshaEn;
  final String pakshaTa;
  final String notesEn;
  final String notesTa;

  const MuhurthamDate({
    required this.dateIso,
    required this.category,
    required this.lagnamEn,
    required this.lagnamTa,
    required this.timing,
    required this.pakshaEn,
    required this.pakshaTa,
    required this.notesEn,
    required this.notesTa,
  });

  DateTime get date => DateTime.parse(dateIso);
}
