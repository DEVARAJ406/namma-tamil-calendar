import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:namma_tamil_calendar/app/app.dart';
import 'package:namma_tamil_calendar/app/app_state.dart';
import 'package:namma_tamil_calendar/data/datasets/festivals_2027_data.dart';
import 'package:namma_tamil_calendar/data/datasets/holidays_2027_data.dart';

void main() {
  testWidgets('Namma Tamil Calendar renders and switches Tamil/English & tabs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final testState = AppState()
      ..isLoading = false
      ..isTamil = true
      ..events = [
        ...Holidays2027Data.holidays,
        ...Festivals2027Data.festivals,
      ];

    await tester.pumpWidget(NammaTamilCalendarApp(initialState: testState));
    await tester.pumpAndSettle();

    // Verify Tamil title and Light theme default initially
    expect(find.text('நம்ம தமிழ் காலண்டர்'), findsOneWidget);
    expect(testState.themeMode, ThemeMode.light);

    // Toggle Light -> Dark -> Light via AppBar button
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(testState.themeMode, ThemeMode.dark);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(testState.themeMode, ThemeMode.light);

    // Toggle to English
    await tester.tap(find.text('ENG'));
    await tester.pumpAndSettle();
    expect(find.text('Namma Tamil Calendar'), findsOneWidget);

    // Navigate to Monthly Calendar tab
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Fasting & Special Days'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Fasting & Special Days'), findsOneWidget);

    // Navigate to Panchangam tab
    await tester.tap(find.text('Panchangam').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Rahu Kalam'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Rahu Kalam'), findsOneWidget);

    // Navigate to Festivals tab
    await tester.tap(find.text('Festivals').last);
    await tester.pumpAndSettle();
    expect(find.text('Pongal (Thai 1)'), findsOneWidget);
  });

  testWidgets('Namma Tamil Calendar launches cleanly with default AppState',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NammaTamilCalendarApp());
    await tester.pumpAndSettle();
    expect(find.text('நம்ம தமிழ் காலண்டர்'), findsOneWidget);
  });
}
