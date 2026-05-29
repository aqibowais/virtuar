import 'package:flutter_test/flutter_test.dart';

import 'package:virtuar/main.dart';

void main() {
  testWidgets('Home screen renders start AR action', (WidgetTester tester) async {
    await tester.pumpWidget(const VirtuarApp());

    expect(find.text('Virtuar'), findsOneWidget);
    expect(find.text('Start AR'), findsOneWidget);
    expect(find.text('Augmented Reality Demo'), findsOneWidget);
  });
}
