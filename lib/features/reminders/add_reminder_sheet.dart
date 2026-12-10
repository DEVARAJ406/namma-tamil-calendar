import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../core/localization/app_strings.dart';
import '../../core/utils/date_formatters.dart';
import '../../models/user_reminder.dart';

class AddReminderSheet extends StatefulWidget {
  final AppState appState;
  final DateTime initialDate;
  final UserReminder? existing;

  const AddReminderSheet({
    super.key,
    required this.appState,
    required this.initialDate,
    this.existing,
  });

  @override
  State<AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<AddReminderSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late ReminderRepeat _repeat;
  late ReminderCategory _category;
  late int _advanceMinutes;
  late int _colorValue;

  static const _colors = [
    0xFF8B1E1E,
    0xFF1B7A43,
    0xFF1565C0,
    0xFFD97706,
    0xFF6A1B9A,
  ];

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _titleController = TextEditingController(text: ex?.title ?? '');
    _notesController = TextEditingController(text: ex?.notes ?? '');
    _selectedDate = ex?.dateTime ?? widget.initialDate;
    _selectedTime = ex != null
        ? TimeOfDay.fromDateTime(ex.dateTime)
        : const TimeOfDay(hour: 8, minute: 0);
    _repeat = ex?.repeat ?? ReminderRepeat.once;
    _category = ex?.category ?? ReminderCategory.personal;
    _advanceMinutes = ex?.advanceMinutes ?? 0;
    _colorValue = ex?.colorValue ?? _colors.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = widget.appState.isTamil;
    final s = AppStrings(isTamil);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null
                    ? s.addReminder
                    : (isTamil ? 'நினைவூட்டலைத் திருத்து' : 'Edit Reminder'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: isTamil ? 'தலைப்பு *' : 'Title *',
                  hintText: isTamil
                      ? "எ.கா: அம்மாவின் பிறந்தநாள்"
                      : "e.g., Mother's Birthday",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return isTamil
                        ? 'தயவுசெய்து தலைப்பை உள்ளிடவும்'
                        : 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: isTamil ? 'குறிப்பு (விருப்பம்)' : 'Notes (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        DateFormatters.formatGregorianShort(
                          _selectedDate,
                          isTamil,
                        ),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.access_time, size: 18),
                      label: Text(_selectedTime.format(context)),
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime,
                        );
                        if (picked != null) {
                          setState(() => _selectedTime = picked);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ReminderCategory>(
                value: _category,
                decoration: InputDecoration(
                  labelText: isTamil ? 'வகை' : 'Category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: ReminderCategory.personal,
                    child: Text(isTamil ? 'தனிப்பட்ட நிகழ்வு' : 'Personal Event'),
                  ),
                  DropdownMenuItem(
                    value: ReminderCategory.birthday,
                    child: Text(isTamil ? 'பிறந்தநாள்' : 'Birthday'),
                  ),
                  DropdownMenuItem(
                    value: ReminderCategory.anniversary,
                    child: Text(isTamil ? 'திருமண நாள்' : 'Anniversary'),
                  ),
                  DropdownMenuItem(
                    value: ReminderCategory.festival,
                    child: Text(isTamil ? 'பண்டிகை / விரதம்' : 'Festival / Fasting'),
                  ),
                  DropdownMenuItem(
                    value: ReminderCategory.government,
                    child: Text(isTamil ? 'அரசு விடுமுறை' : 'Government Holiday'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<ReminderRepeat>(
                      value: _repeat,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'மீண்டும்' : 'Repeat',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: ReminderRepeat.once,
                          child: Text(isTamil ? 'ஒருமுறை' : 'Once'),
                        ),
                        DropdownMenuItem(
                          value: ReminderRepeat.daily,
                          child: Text(isTamil ? 'தினமும்' : 'Daily'),
                        ),
                        DropdownMenuItem(
                          value: ReminderRepeat.weekly,
                          child: Text(isTamil ? 'வாரம்' : 'Weekly'),
                        ),
                        DropdownMenuItem(
                          value: ReminderRepeat.monthly,
                          child: Text(isTamil ? 'மாதம்' : 'Monthly'),
                        ),
                        DropdownMenuItem(
                          value: ReminderRepeat.yearly,
                          child: Text(isTamil ? 'ஆண்டுதோறும்' : 'Yearly'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _repeat = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _advanceMinutes,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'முன் எச்சரிக்கை' : 'Alert Before',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 0,
                          child: Text(isTamil ? 'சரியான நேரம்' : 'On time'),
                        ),
                        DropdownMenuItem(
                          value: 5,
                          child: Text(isTamil ? '5 நிமிடம் முன்' : '5 min before'),
                        ),
                        DropdownMenuItem(
                          value: 15,
                          child: Text(isTamil ? '15 நிமிடம் முன்' : '15 min before'),
                        ),
                        DropdownMenuItem(
                          value: 60,
                          child: Text(isTamil ? '1 மணி முன்' : '1 hour before'),
                        ),
                        DropdownMenuItem(
                          value: 1440,
                          child: Text(isTamil ? '1 நாள் முன்' : '1 day before'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _advanceMinutes = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(isTamil ? 'நிறம்:' : 'Tag Color:'),
                  const SizedBox(width: 12),
                  ..._colors.map((c) {
                    final selected = c == _colorValue;
                    return GestureDetector(
                      onTap: () => setState(() => _colorValue = c),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(s.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    icon: const Icon(Icons.notifications_active),
                    label: Text(s.save),
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      final dt = DateTime(
                        _selectedDate.year,
                        _selectedDate.month,
                        _selectedDate.day,
                        _selectedTime.hour,
                        _selectedTime.minute,
                      );
                      final reminder = UserReminder(
                        id: widget.existing?.id,
                        title: _titleController.text.trim(),
                        notes: _notesController.text.trim(),
                        dateTime: dt,
                        repeat: _repeat,
                        category: _category,
                        advanceMinutes: _advanceMinutes,
                        isEnabled: true,
                        colorValue: _colorValue,
                      );
                      await widget.appState.addOrUpdateReminder(reminder);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
