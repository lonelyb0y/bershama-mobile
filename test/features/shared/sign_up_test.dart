import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bershama_mobile/state/session_notifier.dart';

import '../integration/app_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBundledFonts);

  testWidgets('sign-up creates a local demo profile', (tester) async {
    await openSignUp(tester);
    expect(find.text('Create account').hitTestable(), findsWidgets);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Layla Hany');
    await tester.enterText(fields.at(1), 'layla@example.com');
    await tester.enterText(fields.at(2), 'Al Shifa Pharmacy');
    await tester.enterText(fields.at(3), '+20 100 123 4567');
    await tester.enterText(fields.at(4), 'secret123');
    await tester.enterText(fields.at(5), 'secret123');
    final submit = find.text('Create account').last;
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Choose your workspace'), findsOneWidget);
    final selection = tester.element(find.text('Choose your workspace'));
    final session = selection.read<SessionNotifier>();
    await tester.tap(find.text('Warehouse or Hub Administrator'));
    await tester.pumpAndSettle();
    expect(session.user?.name, 'Layla Hany');
    expect(session.user?.email, 'layla@example.com');
    expect(session.user?.workplace, 'Al Shifa Pharmacy');
    expect(find.text('El Obour operations'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign-up validates its fields', (tester) async {
    await openSignUp(tester);
    final submit = find.text('Create account').last;
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Full name is required.'), findsOneWidget);
    expect(find.text('Work email is required.'), findsOneWidget);
    expect(find.text('Organization name is required.'), findsOneWidget);
    expect(find.text('Phone number is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Layla Hany');
    await tester.enterText(fields.at(1), 'layla@example.com');
    await tester.enterText(fields.at(2), 'Al Shifa Pharmacy');
    await tester.enterText(fields.at(3), '+20 100 123 4567');
    await tester.enterText(fields.at(4), 'secret123');
    await tester.enterText(fields.at(5), 'different');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(find.text('Choose your workspace'), findsNothing);
  });
}

Future<void> openSignUp(WidgetTester tester) async {
  await mountApp(tester, const Size(390, 844));
  await tester.tap(find.bySemanticsLabel('Continue'));
  await tester.pumpAndSettle();
  final create = find.widgetWithText(TextButton, 'Create account');
  await tester.ensureVisible(create);
  await tester.tap(create);
  await tester.pumpAndSettle();
}
