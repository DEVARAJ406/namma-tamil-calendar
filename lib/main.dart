import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/ad_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await AdService.instance.init();
  runApp(const NammaTamilCalendarApp());
}
