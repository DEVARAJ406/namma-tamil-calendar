import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../../config/firebase_config.dart';
import '../../models/festival_event.dart';
import '../../models/user_reminder.dart';
import '../datasets/festivals_2027_data.dart';
import '../datasets/holidays_2027_data.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'namma_tamil_calendar.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE festivals (
            event_id TEXT PRIMARY KEY,
            event_name_ta TEXT NOT NULL,
            event_name_en TEXT NOT NULL,
            event_date TEXT NOT NULL,
            event_category TEXT NOT NULL,
            description_ta TEXT,
            description_en TEXT,
            is_government_holiday INTEGER NOT NULL DEFAULT 0,
            is_provisional INTEGER NOT NULL DEFAULT 0,
            source_reference TEXT,
            last_updated TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE user_reminders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            notes TEXT,
            date_time_iso TEXT NOT NULL,
            repeat_mode TEXT NOT NULL DEFAULT 'once',
            category TEXT NOT NULL DEFAULT 'personal',
            advance_minutes INTEGER NOT NULL DEFAULT 0,
            is_enabled INTEGER NOT NULL DEFAULT 1,
            color_value INTEGER NOT NULL DEFAULT 4287317267
          )
        ''');

        await db.execute('''
          CREATE TABLE favourite_dates (
            date_iso TEXT PRIMARY KEY,
            label TEXT,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE content_versions (
            version_key TEXT PRIMARY KEY,
            updated_at TEXT NOT NULL,
            source_notes TEXT
          )
        ''');

        await _seedInitialData(db);
      },
    );
  }

  Future<void> _seedInitialData(Database db) async {
    final batch = db.batch();
    for (final h in Holidays2027Data.holidays) {
      batch.insert(
        'festivals',
        h.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    for (final f in Festivals2027Data.festivals) {
      batch.insert(
        'festivals',
        f.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    batch.insert(
      'content_versions',
      {
        'version_key': FirebaseConfig.contentVersionKey,
        'updated_at': DateTime.now().toIso8601String(),
        'source_notes': 'Bundled 2027 TN Govt Gazette No.437 + Drik Almanac',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await batch.commit(noResult: true);
  }

  Future<List<FestivalEvent>> getAllEvents() async {
    final db = await database;
    final rows = await db.query('festivals', orderBy: 'event_date ASC');
    return rows.map(FestivalEvent.fromMap).toList();
  }

  Future<void> upsertEvents(List<FestivalEvent> events) async {
    final db = await database;
    final batch = db.batch();
    for (final e in events) {
      batch.insert(
        'festivals',
        e.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<UserReminder>> getReminders() async {
    final db = await database;
    final rows = await db.query('user_reminders', orderBy: 'date_time_iso ASC');
    return rows.map(UserReminder.fromMap).toList();
  }

  Future<int> insertReminder(UserReminder reminder) async {
    final db = await database;
    return db.insert('user_reminders', reminder.toMap());
  }

  Future<int> updateReminder(UserReminder reminder) async {
    final db = await database;
    return db.update(
      'user_reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<int> deleteReminder(int id) async {
    final db = await database;
    return db.delete('user_reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<Set<String>> getFavouriteDates() async {
    final db = await database;
    final rows = await db.query('favourite_dates');
    return rows.map((r) => r['date_iso'] as String).toSet();
  }

  Future<void> toggleFavouriteDate(String dateIso, String label) async {
    final db = await database;
    final existing = await db.query(
      'favourite_dates',
      where: 'date_iso = ?',
      whereArgs: [dateIso],
    );
    if (existing.isEmpty) {
      await db.insert('favourite_dates', {
        'date_iso': dateIso,
        'label': label,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.delete(
        'favourite_dates',
        where: 'date_iso = ?',
        whereArgs: [dateIso],
      );
    }
  }
}
