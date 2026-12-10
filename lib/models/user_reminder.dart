enum ReminderRepeat {
  once,
  daily,
  weekly,
  monthly,
  yearly,
}

enum ReminderCategory {
  personal,
  birthday,
  anniversary,
  festival,
  government,
}

class UserReminder {
  final int? id;
  final String title;
  final String notes;
  final DateTime dateTime;
  final ReminderRepeat repeat;
  final ReminderCategory category;
  final int advanceMinutes; // 0, 5, 15, 60, 1440 (1 day)
  final bool isEnabled;
  final int colorValue;

  const UserReminder({
    this.id,
    required this.title,
    this.notes = '',
    required this.dateTime,
    this.repeat = ReminderRepeat.once,
    this.category = ReminderCategory.personal,
    this.advanceMinutes = 0,
    this.isEnabled = true,
    this.colorValue = 0xFF8B4513,
  });

  UserReminder copyWith({
    int? id,
    String? title,
    String? notes,
    DateTime? dateTime,
    ReminderRepeat? repeat,
    ReminderCategory? category,
    int? advanceMinutes,
    bool? isEnabled,
    int? colorValue,
  }) {
    return UserReminder(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dateTime: dateTime ?? this.dateTime,
      repeat: repeat ?? this.repeat,
      category: category ?? this.category,
      advanceMinutes: advanceMinutes ?? this.advanceMinutes,
      isEnabled: isEnabled ?? this.isEnabled,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'notes': notes,
        'date_time_iso': dateTime.toIso8601String(),
        'repeat_mode': repeat.name,
        'category': category.name,
        'advance_minutes': advanceMinutes,
        'is_enabled': isEnabled ? 1 : 0,
        'color_value': colorValue,
      };

  factory UserReminder.fromMap(Map<String, dynamic> map) {
    return UserReminder(
      id: map['id'] as int?,
      title: map['title'] as String,
      notes: map['notes'] as String? ?? '',
      dateTime: DateTime.parse(map['date_time_iso'] as String),
      repeat: ReminderRepeat.values.firstWhere(
        (e) => e.name == (map['repeat_mode'] as String? ?? 'once'),
        orElse: () => ReminderRepeat.once,
      ),
      category: ReminderCategory.values.firstWhere(
        (e) => e.name == (map['category'] as String? ?? 'personal'),
        orElse: () => ReminderCategory.personal,
      ),
      advanceMinutes: map['advance_minutes'] as int? ?? 0,
      isEnabled: (map['is_enabled'] as int? ?? 1) == 1,
      colorValue: map['color_value'] as int? ?? 0xFF8B4513,
    );
  }
}
