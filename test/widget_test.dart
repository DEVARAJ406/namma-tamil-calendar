import 'package:flutter_test/flutter_test.dart';
import 'package:namma_tamil_calendar/app/app.dart';
import 'package:namma_tamil_calendar/app/app_state.dart';
import 'package:namma_tamil_calendar/data/datasets/festivals_2027_data.dart';
import 'package:namma_tamil_calendar/data/datasets/holidays_2027_data.dart';

void main() {
  testWidgets('Namma Tamil Calendar renders and switches Tamil/English & tabs',
      (WidgetTester tester) async {
    final testState = AppState()
      ..isLoading = false
      ..isTamil = true
      ..events = [
        ...Holidays2027Data.holidays,
        ...Festivals2027Data.festivals,
      ];

    await tester.pumpWidget(NammaTamilCalendarApp(initialState: testState));
    await tester.pumpAndSettle();

    // Verify Tamil title appears initially
    expect(find.text('நம்ம தமிழ் காலண்டர்'), findsOneWidget);

    // Toggle to English
    await tester.tap(find.text('ENG'));
    await tester.pumpAndSettle();
    expect(find.text('Namma Tamil Calendar'), findsOneWidget);

    // Navigate to Monthly Calendar tab
    await tester.tap(find.text('Calendar').last);
    await tester.pumpAndSettle();
    expect(find.text('Fasting & Special Days'), findsOneWidget);

    // Navigate to Panchangam tab
    await tester.tap(find.text('Panchangam').last);
    await tester.pumpAndSettle();
    expect(find.text('Rahu Kalam'), findsOneWidget);

    // Navigate to Festivals tab
    await tester.tap(find.text('Festivals').last);
    await tester.pumpAndSettle();
    expect(find.text('Pongal (Thai 1)'), findsOneWidget);
  });
}
