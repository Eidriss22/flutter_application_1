import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Home renders app bar and Hello text', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MyApp()));

    expect(find.text('First App'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
  });
}
