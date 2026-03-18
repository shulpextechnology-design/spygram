// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';

import 'package:spygram/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SpygramApp());

    // Verify the app loads with the search screen
    expect(find.text('Spygram'), findsWidgets);
  });
}
