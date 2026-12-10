enum EventCategory {
  tnGovt,
  centralGovt,
  bank,
  hindu,
  muslim,
  christian,
  cultural,
}

class FestivalEvent {
  final String eventId;
  final String nameTa;
  final String nameEn;
  final String dateIso; // YYYY-MM-DD
  final EventCategory category;
  final String descriptionTa;
  final String descriptionEn;
  final bool isGovernmentHoliday;
  final bool isProvisional;
  final String sourceReference;
  final String lastUpdated;

  const FestivalEvent({
    required this.eventId,
    required this.nameTa,
    required this.nameEn,
    required this.dateIso,
    required this.category,
    required this.descriptionTa,
    required this.descriptionEn,
    required this.isGovernmentHoliday,
    this.isProvisional = false,
    required this.sourceReference,
    required this.lastUpdated,
  });

  DateTime get date => DateTime.parse(dateIso);

  String displayName(bool isTamil) => isTamil ? nameTa : nameEn;
  String displayDescription(bool isTamil) =>
      isTamil ? descriptionTa : descriptionEn;

  Map<String, dynamic> toMap() => {
        'event_id': eventId,
        'event_name_ta': nameTa,
        'event_name_en': nameEn,
        'event_date': dateIso,
        'event_category': category.name,
        'description_ta': descriptionTa,
        'description_en': descriptionEn,
        'is_government_holiday': isGovernmentHoliday ? 1 : 0,
        'is_provisional': isProvisional ? 1 : 0,
        'source_reference': sourceReference,
        'last_updated': lastUpdated,
      };

  factory FestivalEvent.fromMap(Map<String, dynamic> map) {
    final catName = map['event_category'] as String? ?? 'cultural';
    final cat = EventCategory.values.firstWhere(
      (e) => e.name == catName,
      orElse: () => EventCategory.cultural,
    );
    return FestivalEvent(
      eventId: map['event_id'] as String,
      nameTa: map['event_name_ta'] as String,
      nameEn: map['event_name_en'] as String,
      dateIso: map['event_date'] as String,
      category: cat,
      descriptionTa: map['description_ta'] as String? ?? '',
      descriptionEn: map['description_en'] as String? ?? '',
      isGovernmentHoliday: (map['is_government_holiday'] as int? ?? 0) == 1,
      isProvisional: (map['is_provisional'] as int? ?? 0) == 1,
      sourceReference: map['source_reference'] as String? ?? '',
      lastUpdated: map['last_updated'] as String? ?? '',
    );
  }
}
