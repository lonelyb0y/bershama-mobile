import 'package:bershama_mobile/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots to splash then sign-in', (tester) async {
    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();

    // Screen 01 splash (logo falls back to wordmark without asset)
    expect(find.text('BERSHAMA'), findsWidgets);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Screen 02 sign in
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Sign in securely'), findsOneWidget);
  });
}
