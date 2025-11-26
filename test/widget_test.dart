import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digimon_task/main.dart';

void main() {
  testWidgets('Digimon app loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const DigimonApp());
    expect(find.text('DIGIMON'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
