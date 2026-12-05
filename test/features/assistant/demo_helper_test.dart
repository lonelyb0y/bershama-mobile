import 'package:bershama_mobile/core/constants/app_constants.dart';
import 'package:bershama_mobile/core/routes/app_routes.dart';
import 'package:bershama_mobile/data/repositories/order_repository.dart';
import 'package:bershama_mobile/features/assistant/demo_helper.dart';
import 'package:bershama_mobile/models/role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final helper = DemoHelper();

  test(
    'looks up a product in natural English and checks the batch ID',
    () async {
      final reply = await helper.reply(
        'How many packs of Panadol Advance are in stock?',
        Role.warehouseAdmin,
      );
      expect(
        reply.message,
        allOf(contains('Panadol Advance'), contains('1280')),
      );
      final batch = reply.suggestions.singleWhere(
        (s) => s.route == AppRoutes.batchFefo,
      );
      expect(batch.arguments, {AppRoutes.argMedicineId: 'PND-500-24'});
    },
  );

  test('matches Arabic aliases and punctuated SKU fragments', () async {
    for (final question in [
      'أين أُوجمنتين؟',
      'هل يتوفر AUG‑١G؟',
      'sku aug1g',
    ]) {
      final reply = await helper.reply(
        question,
        Role.pharmacyManager,
        locale: 'ar',
      );
      expect(reply.message, contains('العبوات'));
      expect(reply.message, contains('AUG-1G-14'));
      expect(reply.suggestions.map((s) => s.route), [
        AppRoutes.medicineDetail,
        AppRoutes.medicineCatalog,
      ]);
    }
  });

  test(
    'unknown product, unsupported topic and empty input have no links',
    () async {
      for (final question in [
        'stock for XYZ-500-99?',
        'stock for PND-500-99?',
        'Weather in Cairo?',
        '  ',
      ]) {
        final reply = await helper.reply(question, Role.warehouseAdmin);
        expect(reply.suggestions, isEmpty);
        expect(reply.message, isNot(contains('Panadol')));
      }
    },
  );

  test('medical questions do not look up stock or go online', () async {
    final reply = await helper.reply(
      'Can I give Panadol to my child?',
      Role.pharmacyManager,
    );
    expect(reply.message, contains('medical advice'));
    expect(reply.suggestions, isEmpty);
    expect(reply.allowOnline, isFalse);
  });

  test('never leaks a different role’s workflow or stock', () async {
    for (final role in [Role.driver, null]) {
      for (final question in ['Panadol stock?', 'How do I see orders?']) {
        final reply = await helper.reply(question, role);
        expect(reply.suggestions, isEmpty);
        expect(
          reply.message,
          isNot(anyOf(contains('1280'), contains('Catalog'))),
        );
      }
    }
    expect((await helper.reply('Account', null)).suggestions, isEmpty);
    expect(
      (await helper.reply('Account', Role.driver)).suggestions.single.route,
      AppRoutes.account,
    );
  });

  test(
    'dispatch route ignores typed IDs and requires a checked local order',
    () async {
      final orders = OrderRepository();
      addTearDown(orders.dispose);
      const question = 'Where is the route plan for #FAKE?';
      expect(
        (await helper.reply(question, Role.dispatcher)).suggestions,
        isEmpty,
      );
      final reply = await DemoHelper(orders: orders)
          .reply(question, Role.dispatcher);
      expect(reply.suggestions.single.route, AppRoutes.routePlan);
      expect(reply.suggestions.single.arguments, {
        AppRoutes.argOrderId: AppConstants.sharedOrderId,
      });
    },
  );

  test('driver current stop becomes available only when dispatched', () async {
    const id = AppConstants.sharedOrderId;
    final orders = OrderRepository();
    addTearDown(orders.dispose);
    final helper = DemoHelper(orders: orders);
    const question = 'أين المحطة الحالية؟';
    expect((await helper.reply(question, Role.driver)).suggestions, isEmpty);
    expect(
      orders.completePacking(
        id,
        verifiedPacks: orders.linePacks,
        sealsVerified: true,
      ),
      isTrue,
    );
    expect(orders.enqueue(id), isTrue);
    expect(
      orders.assign(
        id,
        driverId: 'Ahmed Hassan',
        vehicleId: AppConstants.sharedVehicle,
        routeId: AppConstants.sharedRouteId,
      ),
      isTrue,
    );
    expect(orders.releaseRoute(id), isTrue);
    final reply = await helper.reply(question, Role.driver, locale: 'ar');
    expect(reply.suggestions.single.route, AppRoutes.currentStop);
    expect(reply.suggestions.single.arguments, {AppRoutes.argOrderId: id});
  });
}
