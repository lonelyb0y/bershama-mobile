import 'dart:ui' show SemanticsAction;

import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/features/warehouse/inventory_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../integration/app_test_support.dart';

const _carton = ValueKey('inventory-carton');
const _front = ValueKey('inventory-carton-front');

void main() {
  testWidgets(
    'real inventory opens the selected carton and Back keeps search',
    (tester) async {
      await mountApp(tester, const Size(390, 844));
      Navigator.of(tester.element(find.text('Continue')))
          .pushNamed(AppRoutes.inventory);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Low stock'));
      await tester.enterText(find.byType(TextField), 'AUG-1G-14');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('View in 3D'));
      expect(find.text('Mock 3D carton preview'), findsOneWidget);
      expect(find.text('Augmentin 1 g').hitTestable(), findsOneWidget);
      expect(find.text('SKU: AUG-1G-14').hitTestable(), findsOneWidget);
      expect(find.text('Available packs: 420').hitTestable(), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(_front), matching: find.byType(Image)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Image>(
              find.descendant(
                of: find.byKey(_front),
                matching: find.byType(Image),
              ),
            )
            .image,
        isA<AssetImage>().having(
          (asset) => asset.assetName,
          'assetName',
          'assets/images/figma-export/medicine-catalog-1.jpg',
        ),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Mock 3D carton preview'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'AUG-1G-14',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Low stock'))
            .selected,
        isTrue,
      );
      await _tap(tester, find.text('Augmentin 1 g'));
      expect(find.text('Batch & expiry'), findsOneWidget);
      expect(find.textContaining('AUG-1G-14'), findsWidgets);
    },
  );

  testWidgets(
    'drag and accessible controls change the perspective and reset it',
    (tester) async {
      await mountApp(tester, const Size(390, 844));
      Navigator.of(tester.element(find.text('Continue')))
          .pushNamed(AppRoutes.inventory);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('View in 3D').first);
      final semantics = tester.ensureSemantics();
      try {
        List<double> projection() => tester
            .widget<Transform>(find.byKey(_front))
            .transform
            .storage
            .toList();
        final initial = projection();
        expect(initial[3].abs() + initial[7].abs(), greaterThan(0));
        await tester.drag(find.byKey(_carton), const Offset(35, -20));
        await tester.pumpAndSettle();
        expect(projection(), isNot(initial));
        await _useControl(tester, 'Reset rotation');
        expect(projection(), initial);
        await _useControl(tester, 'Rotate left');
        expect(projection(), isNot(initial));
        await _useControl(tester, 'Rotate right');
        expect(
          projection(),
          orderedEquals(initial.map((v) => closeTo(v, 1e-9))),
        );

        for (var i = 0; i < 4; i++) {
          await _useControl(tester, 'Rotate left');
        }
        expect(find.byKey(_front), findsNothing);
        expect(
          find.descendant(
            of: find.byKey(_carton),
            matching: find.byType(Transform),
          ),
          findsAtLeastNWidgets(2),
        );
        await _useControl(tester, 'Reset rotation');
        expect(projection(), initial);
        await _useControl(tester, 'Close preview');
        expect(find.byKey(_carton), findsNothing);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'compact RTL preview has a plain label and scrolls at 200% text',
    (tester) async {
      _setCompactSize(tester);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            _ArabicMaterial(),
            _ArabicWidgets(),
            _ArabicCupertino(),
          ],
          // Only the new overlay is under test at 200%; the existing shared
          // warehouse header does not fit on compact screens at that scale.
          home: MediaQuery.withNoTextScaling(child: const InventoryScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'AMX-500-21');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      final previewAction = find.text('عرض ثلاثي الأبعاد');
      await tester.scrollUntilVisible(
        previewAction,
        60,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await _tap(tester, previewAction);

      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      final title = find.text('معاينة تجريبية للعبوة ثلاثية الأبعاد');
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
      expect(MediaQuery.textScalerOf(tester.element(title)).scale(20), 40);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Amoxicillin 500 mg'),
        ),
        findsOneWidget,
      );
      expect(find.text('رمز الصنف: AMX-500-21'), findsOneWidget);
      expect(find.text('العبوات المتاحة: 640'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(_front), matching: find.byType(Image)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(_front),
          matching: find.text('Amoxicillin'),
        ),
        findsOneWidget,
      );
      await _tap(tester, find.byTooltip('تدوير إلى اليسار'));
      await _tap(tester, find.byTooltip('إغلاق المعاينة'));
      expect(title, findsNothing);
    },
  );
}

void _setCompactSize(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 480);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  expect(target, findsOneWidget);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget);
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _useControl(WidgetTester tester, String label) async {
  final target = find.byTooltip(label);
  final semantics = tester.getSemantics(target).getSemanticsData();
  expect(semantics.tooltip, label);
  expect(semantics.hasAction(SemanticsAction.tap), isTrue);
  await _tap(tester, target);
}

// The app's Arabic localization delegates are being added separately.
class _ArabicMaterial extends LocalizationsDelegate<MaterialLocalizations> {
  const _ArabicMaterial();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';
  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());
  @override
  bool shouldReload(_ArabicMaterial old) => false;
}

class _ArabicWidgets extends LocalizationsDelegate<WidgetsLocalizations> {
  const _ArabicWidgets();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';
  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(const _RtlWidgets());
  @override
  bool shouldReload(_ArabicWidgets old) => false;
}

class _RtlWidgets extends DefaultWidgetsLocalizations {
  const _RtlWidgets();

  @override
  TextDirection get textDirection => TextDirection.rtl;
}

class _ArabicCupertino extends LocalizationsDelegate<CupertinoLocalizations> {
  const _ArabicCupertino();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';
  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultCupertinoLocalizations());
  @override
  bool shouldReload(_ArabicCupertino old) => false;
}
