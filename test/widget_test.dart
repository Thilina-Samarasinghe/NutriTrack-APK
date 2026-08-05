import 'package:flutter_test/flutter_test.dart';
import 'package:nutrition_app/main.dart';

void main() {
  testWidgets('App initializes', (WidgetTester tester) async {
    await tester.pumpWidget(const NutriScienceApp());
    expect(find.text('NutriScience'), findsOneWidget);
  });
}
