import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../cart/application/cart_controller.dart';
import '../../products/data/models/product.dart';
import '../../products/data/product_repository.dart';
import '../data/models/cart_template.dart';

class ApplyTemplateResult {
  final int added;
  final int unavailable;
  const ApplyTemplateResult({required this.added, required this.unavailable});
}

final applyTemplateProvider =
    Provider<Future<ApplyTemplateResult> Function(CartTemplate)>((ref) {
  return (template) async {
    final products = await ref.read(productsListProvider('').future);
    final byId = <int, Product>{for (final p in products) p.id: p};
    final cart = ref.read(cartProvider.notifier);

    int added = 0;
    int unavailable = 0;
    for (final line in template.lines) {
      final product = byId[line.productId];
      if (product == null) {
        unavailable++;
        continue;
      }
      cart.add(product, quantity: line.quantity);
      added++;
    }
    return ApplyTemplateResult(added: added, unavailable: unavailable);
  };
});

const _storageKey = 'cart_templates_v1';

final templatesControllerProvider =
    StateNotifierProvider<TemplatesController, List<CartTemplate>>((ref) {
  return TemplatesController()..bootstrap();
});

class TemplatesController extends StateNotifier<List<CartTemplate>> {
  TemplatesController() : super(const []);

  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => CartTemplate.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      state = list;
    } catch (_) {
      state = const [];
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(state.map((t) => t.toJson()).toList()),
    );
  }

  Future<CartTemplate> saveFromCart({
    required String name,
    required List<CartLine> lines,
  }) async {
    final template = CartTemplate(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? 'Без названия' : name.trim(),
      createdAt: DateTime.now(),
      lines: [
        for (final l in lines)
          TemplateLine(
            productId: l.product.id,
            quantity: l.quantity,
            productName: l.product.name,
            unitLabel: l.product.unitLabel,
            priceSnapshot: l.product.price,
          ),
      ],
    );
    state = [template, ...state];
    await _persist();
    return template;
  }

  Future<void> remove(String id) async {
    state = state.where((t) => t.id != id).toList();
    await _persist();
  }

  Future<void> rename(String id, String newName) async {
    state = [
      for (final t in state)
        if (t.id == id)
          CartTemplate(
            id: t.id,
            name: newName.trim().isEmpty ? t.name : newName.trim(),
            lines: t.lines,
            createdAt: t.createdAt,
          )
        else
          t,
    ];
    await _persist();
  }
}
