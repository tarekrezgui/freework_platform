import 'package:flutter_test/flutter_test.dart';
import 'package:freework_app/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const FreeworkApp());
  });
}