import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/main.dart';

void main() {
  testWidgets('Hisaab app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const HisaabApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
