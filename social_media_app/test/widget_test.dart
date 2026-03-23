// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:social_media_app/main.dart';

void main() {
  testWidgets('Splash screen shows app name', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MySocialApp());

    // Allow the animation to start.
    await tester.pump(const Duration(seconds: 1));

    // Verify that the splash screen shows the app name.
    expect(find.text('WarmSocial'), findsOneWidget);
  });
}
