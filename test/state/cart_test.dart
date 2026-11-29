import 'package:bershama_mobile/state/cart_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seeded demo cart matches Figma: 45 packs / EGP 3990', () {
    final cart = CartNotifier()..seedDemo();
    expect(cart.lineCount, 3);
    expect(cart.totalPacks, 45);
    expect(cart.totalEgp, 3990);
    expect(cart.packsFor('PND-500-24'), 20);
    expect(cart.packsFor('AUG-1G-14'), 10);
  });

  test('quantity stepper never drops below 1 and remove clears line', () {
    final cart = CartNotifier()..seedDemo();
    cart.setPacks('PND-500-24', 0);
    expect(cart.lineCount, 2);
    cart.setPacks('AUG-1G-14', 1);
    expect(cart.packsFor('AUG-1G-14'), 1);
    cart.clear();
    expect(cart.isEmpty, isTrue);
  });
}
