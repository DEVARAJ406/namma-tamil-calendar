class CityLocation {
  final String id;
  final String nameEn;
  final String nameTa;
  final String regionEn;
  final String regionTa;
  final double latitude;
  final double longitude;
  final double utcOffsetHours;
  final String timezoneName;

  const CityLocation({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.regionEn,
    required this.regionTa,
    required this.latitude,
    required this.longitude,
    required this.utcOffsetHours,
    required this.timezoneName,
  });

  String displayName(bool isTamil) => isTamil ? nameTa : nameEn;
  String displayRegion(bool isTamil) => isTamil ? regionTa : regionEn;
}
