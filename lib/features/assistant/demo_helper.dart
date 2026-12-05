import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../data/repositories/medicine_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../models/medicine.dart';
import '../../models/order_status.dart';
import '../../models/role.dart';

enum _Destination {
  inventory(
    AppRoutes.inventory,
    Role.warehouseAdmin,
    'Open inventory',
    'افتح المخزون',
  ),
  batches(
    AppRoutes.batchFefo,
    Role.warehouseAdmin,
    'View batches',
    'اعرض الدفعات',
  ),
  catalog(
    AppRoutes.medicineCatalog,
    Role.pharmacyManager,
    'Open catalog',
    'افتح الكتالوج',
  ),
  product(
    AppRoutes.medicineDetail,
    Role.pharmacyManager,
    'View product details',
    'اعرض تفاصيل الصنف',
  ),
  orders(
    AppRoutes.orderList,
    Role.pharmacyManager,
    'Open orders',
    'افتح الطلبات',
  ),
  queue(
    AppRoutes.assignmentQueue,
    Role.dispatcher,
    'Open assignment queue',
    'افتح قائمة الانتظار',
  ),
  routePlan(
    AppRoutes.routePlan,
    Role.dispatcher,
    'View route plan',
    'اعرض خطة المسار',
  ),
  driverRoute(
    AppRoutes.assignedRoute,
    Role.driver,
    'View my route',
    'اعرض مساري',
  ),
  currentStop(
    AppRoutes.currentStop,
    Role.driver,
    'View current stop',
    'اعرض المحطة الحالية',
  ),
  account(AppRoutes.account, null, 'Open account', 'افتح الحساب'),
  notifications(
    AppRoutes.notifications,
    null,
    'Open notifications',
    'افتح الإشعارات',
  );

  const _Destination(this.route, this.role, this.english, this.arabic);

  final String route;
  final Role? role;
  final String english;
  final String arabic;

  bool allows(Role? active) =>
      active != null && (role == null || active == role);

  bool get needsMedicine => this == batches || this == product;
  bool get needsOrder => this == routePlan || this == currentStop;
}

/// Only the offline lookup can construct a suggestion. Neither bundled text,
/// user input nor text from the relay is interpreted as a route or entity ID.
final class HelperSuggestion {
  const HelperSuggestion._(this._destination, [this._entityId]);

  final _Destination _destination;
  final String? _entityId;

  String get route => _destination.route;
  String label(String locale) =>
      locale == 'ar' ? _destination.arabic : _destination.english;

  Map<String, String>? get arguments {
    final id = _entityId;
    if (id == null) return null;
    return _destination.needsMedicine
        ? AppRoutes.medicineArgs(id)
        : AppRoutes.orderArgs(id);
  }
}

final class HelperReply {
  HelperReply._(
    this.message, [
    List<HelperSuggestion> suggestions = const [],
    this.allowOnline = false,
  ]) : suggestions = List.unmodifiable(suggestions);

  final String message;
  final List<HelperSuggestion> suggestions;
  final bool allowOnline;
}

/// Read-only lookup over bundled workflow guidance and the current demo catalog.
final class DemoHelper {
  DemoHelper({
    MedicineRepository? medicines,
    OrderRepository? orders,
    AssetBundle? bundle,
  }) : _medicines = medicines ?? MedicineRepository(),
       // ignore: prefer_initializing_formals
       _orders = orders,
       _bundle = bundle ?? rootBundle;

  static const _asset = 'assets/data/assistant_knowledge.json';
  final MedicineRepository _medicines;
  final OrderRepository? _orders;
  final AssetBundle _bundle;
  Future<_Knowledge>? _knowledge;

  Future<_Knowledge> _load() => _knowledge ??= _bundle
      .loadString(_asset)
      .then(
        (text) => _Knowledge.fromJson(jsonDecode(text) as Map<String, dynamic>),
      );

  Future<List<String>> prompts(Role? role, {String locale = 'en'}) async {
    if (role == null) return const [];
    final knowledge = await _load();
    return [
      for (final topic in knowledge.topics)
        if (topic.destination.allows(role)) topic.prompt.inLocale(locale),
    ];
  }

  Future<HelperReply> reply(
    String query,
    Role? role, {
    String locale = 'en',
  }) async {
    String copy(String en, String ar) => locale == 'ar' ? ar : en;
    final normalized = _normalize(query);
    if (normalized.isEmpty) {
      return HelperReply._(
        copy(
          'Enter a question to get help.',
          'أدخل سؤالًا للحصول على المساعدة.',
        ),
      );
    }
    if (role == null) {
      return HelperReply._(
        copy(
          'Open a demo workspace to get help for your role.',
          'افتح مساحة عمل تجريبية للحصول على مساعدة تخص دورك.',
        ),
      );
    }

    final knowledge = await _load();
    final phrase = ' $normalized ';
    if (knowledge.medicalPhrases.any(phrase.contains)) {
      return HelperReply._(
        copy(
          'This helper does not give medical advice. Ask a qualified healthcare professional.',
          'لا يقدّم هذا المساعد نصائح طبية. اسأل مختصًا في الرعاية الصحية.',
        ),
      );
    }

    final topic = _bestTopic(knowledge.topics, phrase, role);
    if (topic != null && !topic.destination.allows(role)) {
      return _unavailable(locale);
    }
    final explicitSkus = _completeSku
        .allMatches(normalized)
        .map((match) => match[0]!.replaceAll(' ', ''))
        .toSet();
    final products = (await _medicines.fetchAll())
        .where(
          (medicine) => explicitSkus.isNotEmpty
              ? explicitSkus.contains(
                  _normalize(medicine.sku).replaceAll(' ', ''),
                )
              : _matchesProduct(
                  medicine,
                  phrase,
                  knowledge.medicineAliases[medicine.id] ?? const [],
                ),
        )
        .toList(growable: false);
    final stockRole =
        role == Role.warehouseAdmin || role == Role.pharmacyManager;
    if (products.isNotEmpty && !stockRole) return _unavailable(locale);
    if (products.length > 1) {
      return HelperReply._(
        copy(
          'More than one demo product matches. Ask about one name or SKU at a time.',
          'تطابق أكثر من صنف تجريبي. اسأل عن اسم أو رمز صنف واحد في كل مرة.',
        ),
      );
    }
    if (products.isNotEmpty) {
      final product = products.single;
      final warehouse = role == Role.warehouseAdmin;
      return HelperReply._(
        copy(
          '${product.name} (${product.sku}) — ${product.availablePacks} available packs in the demo. This is not live stock.',
          '${product.name} (${product.sku}) — العبوات المتاحة في التجربة: ${product.availablePacks}. هذه ليست بيانات مخزون مباشرة.',
        ),
        [
          HelperSuggestion._(
            warehouse ? _Destination.batches : _Destination.product,
            product.id,
          ),
          HelperSuggestion._(
            warehouse ? _Destination.inventory : _Destination.catalog,
          ),
        ],
        true,
      );
    }
    if (topic == null) {
      return HelperReply._(
        copy(
          'No match in demo help. Try a suggested question or, in Inventory or Catalog, a product name or SKU.',
          'لم نجد تطابقًا في المساعدة التجريبية. جرّب سؤالًا مقترحًا، أو اسم صنف أو رمزه في المخزون أو الكتالوج.',
        ),
      );
    }
    final destination = topic.destination;
    final suggestion = switch (destination) {
      _Destination.batches => const HelperSuggestion._(_Destination.inventory),
      _ when destination.needsOrder => _orderSuggestion(destination),
      _ => HelperSuggestion._(destination),
    };
    return HelperReply._(
      suggestion == null
          ? copy(
              'This destination is not available in the current demo workflow.',
              'هذه الصفحة غير متاحة في المرحلة الحالية من سير العمل التجريبي.',
            )
          : topic.message.inLocale(locale),
      [?suggestion],
      suggestion != null,
    );
  }

  bool canOpen(HelperSuggestion suggestion, Role? role) {
    final destination = suggestion._destination;
    if (!destination.allows(role)) return false;
    if (!destination.needsOrder) return true;
    return _orderSuggestion(destination)?._entityId == suggestion._entityId;
  }

  HelperSuggestion? _orderSuggestion(_Destination destination) {
    final order = _orders?.byId(AppConstants.sharedOrderId);
    if (order == null ||
        (destination == _Destination.currentStop &&
            order.lifecycle != OrderLifecycle.dispatched)) {
      return null;
    }
    return HelperSuggestion._(destination, order.id);
  }
}

HelperReply _unavailable(String locale) => HelperReply._(
  locale == 'ar'
      ? 'هذه المعلومات غير متاحة في مساحة عملك الحالية.'
      : 'That information is not available in your current workspace.',
);

_Topic? _bestTopic(List<_Topic> topics, String phrase, Role role) {
  _Topic? best;
  var score = 0;
  for (final topic in topics) {
    for (final alias in topic.aliases) {
      final weight =
          alias.length * 2 + (topic.destination.allows(role) ? 1 : 0);
      if (weight > score && phrase.contains(alias)) {
        best = topic;
        score = weight;
      }
    }
  }
  return best;
}

bool _matchesProduct(Medicine medicine, String phrase, List<String> aliases) {
  if ([
    medicine.name,
    ...aliases,
  ].any((alias) => phrase.contains(_padded(alias)))) {
    return true;
  }
  final parts = _normalize(medicine.sku).split(' ');
  // Recognize whole ID segments both spaced and joined (AUG-1G or AUG1G).
  // Bare strength/pack numbers are not specific enough to identify a product.
  for (var start = 0; start < parts.length; start++) {
    for (var end = start + 1; end <= parts.length; end++) {
      final segment = parts.sublist(start, end);
      final joined = segment.join();
      if (joined.length < 3 || !_asciiLetter.hasMatch(joined)) continue;
      if (phrase.contains(' ${segment.join(' ')} ') ||
          phrase.contains(' $joined ')) {
        return true;
      }
    }
  }
  return false;
}

final _asciiLetter = RegExp('[a-z]');
final _completeSku = RegExp(r'\b[a-z]{3} ?[0-9]{1,4}[a-z]? ?[0-9]{2}\b');
final _arabicMarks = RegExp(
  r'[\u0610-\u061a\u0640\u064b-\u065f\u0670\u06d6-\u06ed]',
);
final _arabicAlef = RegExp('[أإآٱ]');
final _arabicDigits = RegExp('[٠-٩۰-۹]');
final _wordSeparators = RegExp(r'[^a-z0-9\u0621-\u063a\u0641-\u064a]+');

String _normalize(String value) => value
    .toLowerCase()
    .replaceAll(_arabicMarks, '')
    .replaceAll(_arabicAlef, 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAllMapped(_arabicDigits, (m) {
      final code = m[0]!.codeUnitAt(0);
      return (code - (code >= 0x06f0 ? 0x06f0 : 0x0660)).toString();
    })
    .replaceAll(_wordSeparators, ' ')
    .trim();

String _padded(String value) => ' ${_normalize(value)} ';

final class _Knowledge {
  _Knowledge.fromJson(Map<String, dynamic> json)
    : topics = (json['topics'] as List)
          .cast<Map<String, dynamic>>()
          .map(_Topic.fromJson)
          .toList(),
      medicalPhrases = (json['medicalPhrases'] as List)
          .cast<String>()
          .map(_padded)
          .toList(),
      medicineAliases = (json['medicineAliases'] as Map<String, dynamic>).map(
        (id, aliases) => MapEntry(id, (aliases as List).cast<String>()),
      );

  final List<_Topic> topics;
  final List<String> medicalPhrases;
  final Map<String, List<String>> medicineAliases;
}

final class _Topic {
  _Topic.fromJson(Map<String, dynamic> json)
    : destination = _Destination.values.byName(json['destination'] as String),
      aliases = (json['aliases'] as List).cast<String>().map(_padded).toList(),
      prompt = _Bilingual.fromJson(json['prompt'] as Map<String, dynamic>),
      message = _Bilingual.fromJson(json['message'] as Map<String, dynamic>);

  final _Destination destination;
  final List<String> aliases;
  final _Bilingual prompt;
  final _Bilingual message;
}

final class _Bilingual {
  _Bilingual.fromJson(Map<String, dynamic> json)
    : english = json['en'] as String,
      arabic = json['ar'] as String;

  final String english;
  final String arabic;

  String inLocale(String locale) => locale == 'ar' ? arabic : english;
}
