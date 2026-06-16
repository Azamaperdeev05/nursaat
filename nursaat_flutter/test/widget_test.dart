import 'package:flutter_test/flutter_test.dart';
import 'package:nursaat/app.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const NurSaatApp());
    expect(find.byType(NurSaatApp), findsOneWidget);
  });
}
