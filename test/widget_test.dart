// Basic smoke test for Neon Match.
//
// Verifies the app launches to the menu and shows the mode options.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:match_pair_ex2/main.dart';

void main() {
  testWidgets('Menu shows title and difficulty modes', (WidgetTester tester) async {
    await tester.pumpWidget(const NeonMatchApp());
    await tester.pump();

    expect(find.text('NEON MATCH'), findsOneWidget);
    expect(find.text('CHILL'), findsOneWidget);
    expect(find.text('BLITZ'), findsOneWidget);
    expect(find.text('GAUNTLET'), findsOneWidget);
  });
}
