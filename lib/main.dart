import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/ad_service.dart';
import 'services/notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Never render an invisible/black box on release build widget errors.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFFFFF9F1),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Display error: ${details.exceptionAsString()}',
            style: const TextStyle(color: Color(0xFF8B1E1E), fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  };

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    return true;
  };

  runApp(const NammaTamilCalendarApp());

  // Defer native plugin initialization until after the first UI frame renders.
  unawaited(_initBackgroundServices());
}

Future<void> _initBackgroundServices() async {
  await Future<void>.delayed(const Duration(milliseconds: 800));
  try {
    await NotificationService.instance.init();
  } catch (_) {}
  try {
    await AdService.instance.init();
  } catch (_) {}
}
