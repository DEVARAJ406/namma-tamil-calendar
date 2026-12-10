/// Remote content sync & Firebase configuration placeholder.
///
/// The app works 100% offline-first via SQLite. When you are ready to publish
/// live festival corrections (e.g., provisional Muslim moon-sighting confirmations)
/// without releasing a new APK, host a JSON manifest or connect Firebase Firestore
/// and update [remoteManifestUrl] / [isFirebaseEnabled].
class FirebaseConfig {
  static const bool isFirebaseEnabled = false;

  /// Optional HTTPS JSON endpoint for over-the-air festival/holiday updates.
  /// Leave empty to operate purely offline until configured.
  static const String remoteManifestUrl = '';

  static const String contentVersionKey = '2027.1.0';
}
