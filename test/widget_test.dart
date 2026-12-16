import 'package:flutter_test/flutter_test.dart';
import 'package:tadaaroj_almoratab/app.dart';

void main() {
  testWidgets('SalaryApp basic widget smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SalaryApp());
    await tester.pump(const Duration(milliseconds: 6000));
    expect(find.byType(SalaryApp), findsOneWidget);
  });
}
