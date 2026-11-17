import 'package:flutter_test/flutter_test.dart';
import 'package:retailos_app/main.dart';

void main() {
  testWidgets('RetailOSApp loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RetailOSApp());
    expect(find.byType(RetailOSApp), findsOneWidget);
  });
}
