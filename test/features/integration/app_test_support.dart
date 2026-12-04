import 'package:bershama_mobile/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadBundledFonts() async {
  final font = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    font.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  await font.load();
}

Future<void> mountApp(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(const BershamaApp());
  await settle(tester, 'app startup');
}

Future<void> settle(WidgetTester tester, String step) async {
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: step);
}
