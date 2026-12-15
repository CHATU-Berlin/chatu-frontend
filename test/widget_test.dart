import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chatu/widgets/bot_icon.dart';

void main() {
  testWidgets('BotIcon renders IconData correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BotIcon(
            icon: Icons.ac_unit,
            size: 24.0,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.ac_unit), findsOneWidget);
  });
}
