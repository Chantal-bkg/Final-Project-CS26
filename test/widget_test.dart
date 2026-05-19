import 'package:final_project/app_theme.dart';
import 'package:final_project/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Dumuni widgets use the shared premium language',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: const [
                DumuniCard(child: Text('Carte')),
                SizedBox(height: 16),
                DumuniPrimaryButton(label: 'Réserver'),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Carte'), findsOneWidget);
    expect(find.text('Réserver'), findsOneWidget);
    expect(find.byType(DumuniCard), findsOneWidget);
    expect(find.byType(DumuniPrimaryButton), findsOneWidget);
  });
}
