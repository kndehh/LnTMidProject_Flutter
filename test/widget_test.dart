import 'package:flutter_test/flutter_test.dart';

import 'package:lntmidproject/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
