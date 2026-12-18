import 'package:flutter_application_1/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Steadfast renders Today dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const SteadfastApp());
    await tester.pump();

    expect(find.text('STEADFAST'), findsOneWidget);
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Night'), findsOneWidget);
  });
}
