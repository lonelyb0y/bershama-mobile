import 'package:bershama_mobile/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots to Figma splash then sign-in', (tester) async {
    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();

    // Screen 01 splash = real Figma start-screen image + Continue.
    expect(find.byType(Image), findsWidgets);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Screen 02 sign in (Figma copy)
    expect(find.text('Welcome to BERSHAMA'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Sign in securely'), findsOneWidget);
  });
}
