import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:virtuar/main.dart';

void main() {
  testWidgets('App bootstraps into loading state', (WidgetTester tester) async {
    await tester.pumpWidget(const VirtuarApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
