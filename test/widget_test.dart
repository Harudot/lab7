import 'package:flutter_test/flutter_test.dart';
import 'package:lab7/main.dart';
import 'package:lab7/weather_service.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Байршлын цэснээс Дарханыг сонгоно', (tester) async {
    await tester.pumpWidget(const WeatherApp());
    await tester.pumpAndSettle();
    expect(find.text('Эрдэнэт'), findsOneWidget);
    await tester.tap(find.byTooltip('Байршил сонгох'));
    await tester.pumpAndSettle();
    expect(find.text('Хөвсгөл (Мөрөн)'), findsOneWidget);
    await tester.tap(find.widgetWithText(CheckedPopupMenuItem<City>, 'Дархан'));
    await tester.pumpAndSettle();
    expect(find.text('Дархан'), findsOneWidget);
  });
}
