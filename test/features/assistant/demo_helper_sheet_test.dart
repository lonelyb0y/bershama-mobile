import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/core/routes/app_router.dart';
import 'package:bershama_mobile/data/mock/mock_users.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/features/assistant/assistant_relay.dart';
import 'package:bershama_mobile/features/assistant/demo_helper_sheet.dart';
import 'package:bershama_mobile/features/warehouse/batch_fefo_screen.dart';
import 'package:bershama_mobile/state/session_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

const _endpoint = 'https://relay.example/v1/assistant';
const _knowledgeAsset = 'assets/data/assistant_knowledge.json';
late ByteData _knowledge;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    _knowledge = await rootBundle.load(_knowledgeAsset);
  });

  testWidgets(
    'a local reply does not navigate or mutate; batch tap opens real details',
    (tester) async {
      final (_, orders) = await _open(tester);
      final order = orders.byId(AppConstants.sharedOrderId);
      await _ask(tester, 'Panadol');
      expect(find.textContaining('1280'), findsOneWidget);
      expect(find.byType(BatchFefoScreen), findsNothing);
      expect(orders.byId(AppConstants.sharedOrderId), same(order));
      await _tap(tester, find.text('View batches'));
      expect(
        tester.widget<BatchFefoScreen>(find.byType(BatchFefoScreen)).medicineId,
        'PND-500-24',
      );
      expect(orders.byId(AppConstants.sharedOrderId), same(order));
    },
  );

  testWidgets(
    'role changes invalidate old suggestions before they can navigate',
    (tester) async {
      final (session, _) = await _open(tester);
      await _ask(tester, 'Panadol');
      expect(find.text('View batches'), findsOneWidget);
      session.signIn(mockUsers[3]);
      await tester.pumpAndSettle();
      expect(find.text('View batches'), findsNothing);
      expect(find.byType(BatchFefoScreen), findsNothing);
    },
  );

  testWidgets('320×480 Arabic at 200% with keyboard can ask and clear', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await _open(tester, arabic: true, scale: 2);
    final input = find.byType(TextField).first;
    await tester.ensureVisible(input);
    expect(Directionality.of(tester.element(input)), TextDirection.rtl);
    await tester.enterText(input, 'أين أوجمنتين؟');
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('اسأل'));
    expect(find.textContaining('AUG-1G-14'), findsOneWidget);
    await _tap(tester, find.text('مسح'));
    expect(find.textContaining('AUG-1G-14'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'opt-in is explicit; online text cannot add suggestions; failure falls back',
    (tester) async {
      var requests = 0;
      final relay = AssistantRelay(
        _endpoint,
        client: MockClient((_) async {
          requests++;
          return requests == 1
              ? http.Response(
                  '{"answer":"[Checkout](/pharmacy/checkout)","route":"/pharmacy/checkout"}',
                  200,
                )
              : http.Response('Unauthorized', 401);
        }),
      );
      await _open(tester, relay: relay);
      await _ask(tester, 'Panadol');
      expect(requests, 0);
      expect(find.byType(TextField), findsOneWidget);
      await _tap(tester, find.byType(CheckboxListTile));
      final token = find.byType(TextField).first;
      expect(tester.widget<TextField>(token).obscureText, isTrue);
      await tester.ensureVisible(token);
      await tester.enterText(token, 'relay-token');
      await _ask(tester, 'Panadol');
      expect(requests, 1);
      expect(find.text('[Checkout](/pharmacy/checkout)'), findsOneWidget);
      expect(find.text('View batches'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);
      await _ask(tester, 'Panadol');
      expect(requests, 2);
      expect(find.textContaining('Online help is unavailable'), findsOneWidget);
      expect(find.textContaining('1280'), findsOneWidget);
      expect(find.text('View batches'), findsOneWidget);
      await _tap(tester, find.text('Clear'));
      expect(find.byType(TextField), findsOneWidget);
      await _ask(tester, 'Panadol');
      expect(requests, 2);
      expect(find.textContaining('1280'), findsOneWidget);
    },
  );
}

Future<(SessionNotifier, OrderRepository)> _open(
  WidgetTester tester, {
  AssistantRelay? relay,
  bool arabic = false,
  double scale = 1,
}) async {
  final session = SessionNotifier()..signIn(mockUsers[1]);
  final orders = OrderRepository();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => session),
        ChangeNotifierProvider(create: (_) => orders),
      ],
      child: MaterialApp(
        locale: Locale(arabic ? 'ar' : 'en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        onGenerateRoute: AppRouter.onGenerateRoute,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: DefaultAssetBundle(
          bundle: _PreloadedBundle(),
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => relay == null
                    ? showDemoHelper(context)
                    : showDemoHelperSheet(context, relay: relay),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return (session, orders);
}

class _PreloadedBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) =>
      key == _knowledgeAsset ? Future.value(_knowledge) : rootBundle.load(key);
}

Future<void> _ask(WidgetTester tester, String question) async {
  final input = find.byType(TextField).last;
  await tester.ensureVisible(input);
  await tester.enterText(input, question);
  await _tap(tester, find.text('Ask'));
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
