import 'package:bershama_mobile/app.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/state/session_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('language can be switched from the splash on a small phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 480);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    final original = tester
        .element(find.text('Open demo accounts'))
        .read<OrderRepository>();

    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    final demo = find.text('افتح الحسابات التجريبية');
    final splash = tester.element(demo);
    expect(Localizations.localeOf(splash).languageCode, 'ar');
    expect(Directionality.of(splash), TextDirection.rtl);
    expect(splash.read<OrderRepository>(), same(original));
    expect(tester.takeException(), isNull);

    await tester.tap(demo);
    await tester.pumpAndSettle();
    expect(find.text('اختار مساحة العمل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic landscape demo exposes labeled workspace actions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(480, 320);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    tester
        .element(find.text('Open demo accounts'))
        .read<SessionNotifier>()
        .setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('افتح الحسابات التجريبية'));
    await tester.pumpAndSettle();
    final warehouse = find.text('مسؤول المخزن أو المركز');
    await tester.scrollUntilVisible(warehouse, 80);
    await tester.ensureVisible(warehouse);
    await tester.pumpAndSettle();
    await tester.tap(warehouse);
    await tester.pumpAndSettle();
    expect(find.byTooltip('مساعدة'), findsOneWidget);
    expect(find.byTooltip('الإشعارات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
