import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallmagic/main.dart';

void main() {
  testWidgets('WallMagic App Loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WallMagicApp());

    // Verify app title shows
    expect(find.text('WallMagic'), findsWidgets);

    // Verify splash screen appears
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // App should navigate to auth screen
    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('Auth Screen has email and password fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WallMagicApp());

    // Wait for navigation
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verify email and password fields exist
    expect(find.byIcon(Icons.email), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsOneWidget);

    // Verify buttons exist
    expect(find.byType(ElevatedButton), findsWidgets);
  });

  testWidgets('Login button works', (WidgetTester tester) async {
    await tester.pumpWidget(const WallMagicApp());

    // Wait for navigation
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Enter email
    await tester.enterText(find.byIcon(Icons.email), 'test@example.com');

    // Enter password
    await tester.enterText(find.byIcon(Icons.lock), 'password123');

    // Tap login button
    await tester.tap(find.widgetWithText(ElevatedButton, 'Enter Magic'));
    await tester.pumpAndSettle();

    // Should navigate to home screen
    expect(find.text('WallMagic'), findsWidgets);
  });

  testWidgets('Home screen shows image picker buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WallMagicApp());

    // Navigate through splash and auth
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Login
    await tester.enterText(find.byIcon(Icons.email), 'test@test.com');
    await tester.enterText(find.byIcon(Icons.lock), 'pass');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Enter Magic'));
    await tester.pumpAndSettle();

    // Verify home screen buttons
    expect(find.byIcon(Icons.camera_alt), findsOneWidget);
    expect(find.byIcon(Icons.image_search), findsOneWidget);
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });

  testWidgets('Logout button works', (WidgetTester tester) async {
    await tester.pumpWidget(const WallMagicApp());

    // Navigate to home
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await tester.enterText(find.byIcon(Icons.email), 'test@test.com');
    await tester.enterText(find.byIcon(Icons.lock), 'pass');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Enter Magic'));
    await tester.pumpAndSettle();

    // Click logout
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    // Should be back at auth screen
    expect(find.byIcon(Icons.email), findsOneWidget);
  });
}
