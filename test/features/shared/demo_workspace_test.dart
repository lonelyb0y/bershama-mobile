import 'package:bershama_mobile/app.dart';
import 'package:bershama_mobile/core/routes/app_router.dart';
import 'package:bershama_mobile/data/mock/mock_users.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/state/session_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('Inter');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      font.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
    }
    await font.load();
  });

  testWidgets('splash opens demo account chooser separately from Continue', (
    tester,
  ) async {
    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    expect(find.text('Open demo accounts'), findsOneWidget);
    await tester.tap(find.text('Open demo accounts'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your workspace'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
  });

  for (final user in mockUsers) {
    testWidgets('${user.role.title} demo opens its dashboard and account', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const BershamaApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open demo accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(user.role.title));
      await tester.pumpAndSettle();
      expect(
        tester.element(find.text('Account')).read<SessionNotifier>().user,
        user,
      );
      final dashboardRoute = tester.element(find.text('Account'));
      expect(
        ModalRoute.of(dashboardRoute)?.settings.name,
        AppRouter.dashboardFor(user.role),
      );
    });
  }

  testWidgets(
    'account can switch workspace without replacing shared order repository',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const BershamaApp());
      await tester.pumpAndSettle();
      final repo = tester
          .element(find.text('Continue'))
          .read<OrderRepository>();
      await tester.tap(find.text('Open demo accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pharmacy Manager'));
      await tester.pumpAndSettle();
      final acct = find.text('Account');
      await tester.tap(acct);
      await tester.pumpAndSettle();
      expect(find.text('Dr. Mariam Adel'), findsOneWidget);
      final switcher = find.text('Switch demo workspace');
      await tester.scrollUntilVisible(switcher, 120);
      await tester.tap(switcher);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delivery Driver'));
      await tester.pumpAndSettle();
      final account = tester.element(find.text('Account'));
      expect(account.read<SessionNotifier>().user, mockUsers.last);
      expect(account.read<OrderRepository>(), same(repo));
    },
  );

  testWidgets('compact chooser reaches Driver and root chooser has no Back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const BershamaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open demo accounts'));
    await tester.pumpAndSettle();
    // Splash remains beneath the chooser, so this is a cancellable route.
    expect(find.byTooltip('Back'), findsOneWidget);
    final driver = find.text('Delivery Driver');
    await tester.scrollUntilVisible(driver, 100);
    final driverCard = find.ancestor(
      of: driver,
      matching: find.byType(InkWell),
    );
    await tester.ensureVisible(driverCard);
    await tester.pumpAndSettle();
    await tester.tap(driverCard);
    await tester.pumpAndSettle();
    expect(
      tester.element(find.text('Account')).read<SessionNotifier>().user,
      mockUsers.last,
    );
    expect(
      Navigator.of(tester.element(find.text('Account'))).canPop(),
      isFalse,
    );
  });

  testWidgets(
    'nested switch can cancel, then switch roles twice without stale stack',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const BershamaApp());
      await tester.pumpAndSettle();
      final repo = tester
          .element(find.text('Continue'))
          .read<OrderRepository>();
      await tester.tap(find.text('Open demo accounts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pharmacy Manager'));
      await tester.pumpAndSettle();
      final accountTab = find.text('Account');
      await tester.tap(accountTab);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Switch demo workspace'), 100);
      await tester.tap(find.text('Switch demo workspace'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Back'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(accountTab, findsOneWidget);
      expect(
        tester.element(accountTab).read<SessionNotifier>().user,
        mockUsers.first,
      );

      await tester.tap(accountTab);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Switch demo workspace'), 100);
      await tester.tap(find.text('Switch demo workspace'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Delivery Driver'), 100);
      await tester.tap(find.text('Delivery Driver'));
      await tester.pumpAndSettle();
      final dashboard = tester.element(find.text('Account'));
      expect(dashboard.read<SessionNotifier>().user, mockUsers.last);
      expect(Navigator.of(dashboard).canPop(), isFalse);
      expect(dashboard.read<OrderRepository>(), same(repo));
      expect(dashboard.read<SessionNotifier>().themeMode, ThemeMode.light);

      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Switch demo workspace'), 100);
      await tester.tap(find.text('Switch demo workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logistics Dispatcher'));
      await tester.pumpAndSettle();
      final switchedDashboard = tester.element(find.text('Account'));
      expect(switchedDashboard.read<SessionNotifier>().user, mockUsers[2]);
      expect(Navigator.of(switchedDashboard).canPop(), isFalse);
      expect(switchedDashboard.read<OrderRepository>(), same(repo));
    },
  );
}
