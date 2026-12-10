import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/firebase_config.dart';
import '../data/database/db_helper.dart';
import '../models/festival_event.dart';

class SyncResult {
  final bool updated;
  final String messageEn;
  final String messageTa;

  const SyncResult({
    required this.updated,
    required this.messageEn,
    required this.messageTa,
  });
}

/// Manages over-the-air festival/holiday corrections (e.g., provisional Muslim
/// moon-sighting confirmations or newly announced government holidays) without
/// requiring an APK update. Works cleanly offline when no remote URL is set.
class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  Future<SyncResult> checkForUpdates() async {
    if (FirebaseConfig.remoteManifestUrl.isEmpty) {
      return const SyncResult(
        updated: false,
        messageEn: 'Offline calendar data is active and up to date (2027.1.0).',
        messageTa: 'ஆஃப்லைன் காலண்டர் தரவு புதுப்பித்த நிலையில் உள்ளது (2027.1.0).',
      );
    }

    try {
      final response = await http
          .get(Uri.parse(FirebaseConfig.remoteManifestUrl))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return const SyncResult(
          updated: false,
          messageEn: 'Could not reach update server; using local offline data.',
          messageTa: 'புதுப்பிப்பு சேவையகத்தை அணுக முடியவில்லை; ஆஃப்லைன் தரவு பயன்பாட்டில் உள்ளது.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final list = (decoded['events'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .map(FestivalEvent.fromMap)
          .toList();

      if (list.isNotEmpty) {
        await DbHelper.instance.upsertEvents(list);
      }
      return SyncResult(
        updated: list.isNotEmpty,
        messageEn: 'Synced ${list.length} calendar records.',
        messageTa: '${list.length} காலண்டர் பதிவுகள் புதுப்பிக்கப்பட்டன.',
      );
    } catch (_) {
      return const SyncResult(
        updated: false,
        messageEn: 'No internet connection; continuing in offline mode.',
        messageTa: 'இணைய இணைப்பு இல்லை; ஆஃப்லைன் பயன்முறையில் தொடர்கிறது.',
      );
    }
  }
}
