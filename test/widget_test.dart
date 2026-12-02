import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nawaawi/main.dart';

void main() {
  testWidgets('administrator can sign in and open student records', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NawaawiApp());

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'admin');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Admin 👋'), findsOneWidget);
    await tester.tap(find.text('Students').first);
    await tester.pumpAndSettle();
    expect(find.text('Student directory'), findsOneWidget);
    expect(find.text('Amina Yusuf'), findsOneWidget);

    await tester.tap(find.text('Announcements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New announcement'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Library hours');
    await tester.enterText(find.byType(TextField).at(1), 'Open until 5 PM.');
    await tester.tap(find.widgetWithText(FilledButton, 'Publish'));
    await tester.pumpAndSettle();

    expect(find.text('Library hours'), findsOneWidget);
  });

  testWidgets('student sign-up leads to a student-only portal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NawaawiApp());

    await tester.ensureVisible(find.text('Create an account'));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Amina Yusuf');
    await tester.enterText(find.byType(TextFormField).at(1), 'amina');
    await tester.enterText(find.byType(TextFormField).at(2), 'password');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Amina 👋'), findsOneWidget);
    expect(find.text('Students'), findsNothing);
    expect(find.text('Average score'), findsOneWidget);
  });

  testWidgets('sign-in validates required credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NawaawiApp());

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your username'), findsNWidgets(2));
    expect(find.text('Enter your password'), findsNWidgets(2));
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
