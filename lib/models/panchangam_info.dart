class PanchangamInfo {
  final DateTime date;
  final String cityId;
  final String calculationMethod; // Drik (Lahiri Ayanamsa)
  final String sunrise;
  final String sunset;
  final String tithiEn;
  final String tithiTa;
  final String tithiEndTime;
  final String pakshaEn; // Valarpirai (Shukla) / Theipirai (Krishna)
  final String pakshaTa;
  final int tithiNumber; // 1..30
  final String nakshatramEn;
  final String nakshatramTa;
  final String nakshatramEndTime;
  final int nakshatraIndex; // 0..26
  final String yogamEn;
  final String yogamTa;
  final String karanamEn;
  final String karanamTa;
  final String rahuKalam;
  final String yamagandam;
  final String kuligai;
  final String nallaNeramMorning;
  final String nallaNeramEvening;
  final String gowriMorning;
  final String gowriEvening;
  final String chandrashtamamEn;
  final String chandrashtamamTa;
  final String soolamEn;
  final String soolamTa;
  final String pariharamEn;
  final String pariharamTa;
  final bool isAmavasai;
  final bool isPournami;
  final bool isPradosham;
  final bool isEkadashi;
  final bool isSashti;
  final bool isKrithigai;
  final bool isAshtami;
  final bool isNavami;
  final bool isKariNaal;
  final String moonPhaseEn;
  final String moonPhaseTa;
  final double moonIlluminationPercent;

  const PanchangamInfo({
    required this.date,
    required this.cityId,
    required this.calculationMethod,
    required this.sunrise,
    required this.sunset,
    required this.tithiEn,
    required this.tithiTa,
    required this.tithiEndTime,
    required this.pakshaEn,
    required this.pakshaTa,
    required this.tithiNumber,
    required this.nakshatramEn,
    required this.nakshatramTa,
    required this.nakshatramEndTime,
    required this.nakshatraIndex,
    required this.yogamEn,
    required this.yogamTa,
    required this.karanamEn,
    required this.karanamTa,
    required this.rahuKalam,
    required this.yamagandam,
    required this.kuligai,
    required this.nallaNeramMorning,
    required this.nallaNeramEvening,
    required this.gowriMorning,
    required this.gowriEvening,
    required this.chandrashtamamEn,
    required this.chandrashtamamTa,
    required this.soolamEn,
    required this.soolamTa,
    required this.pariharamEn,
    required this.pariharamTa,
    required this.isAmavasai,
    required this.isPournami,
    required this.isPradosham,
    required this.isEkadashi,
    required this.isSashti,
    required this.isKrithigai,
    required this.isAshtami,
    required this.isNavami,
    required this.isKariNaal,
    required this.moonPhaseEn,
    required this.moonPhaseTa,
    required this.moonIlluminationPercent,
  });
}
