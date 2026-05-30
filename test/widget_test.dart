import 'package:flutter_test/flutter_test.dart';

import 'package:virtuar/main.dart';

void main() {
  testWidgets('App shows welcome screen on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const VirtuarApp());

    expect(find.text('Virtuar'), findsOneWidget);
    expect(find.text('Launch AR Experience'), findsOneWidget);
  });
}
