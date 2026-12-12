import 'dart:async';
import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/ad_service.dart';
import 'services/notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NammaTamilCalendarApp());

  // Initialize platform plugins after the first UI frame is scheduled so a slow
  // or failing native SDK call never blocks app launch on a black screen.
  unawaited(_initBackgroundServices());
}

Future<void> _initBackgroundServices() async {
  try {
    await NotificationService.instance.init();
  } catch (_) {}
  try {
    await AdService.instance.init();
  } catch (_) {}
}
