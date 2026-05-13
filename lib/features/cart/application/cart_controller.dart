import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../products/data/models/product.dart';

class CartLine {
  final Product product;
  final double quantity;

  const CartLine({required this.product, required this.quantity});

  CartLine copyWith({double? quantity}) =>
      CartLine(product: product, quantity: quantity ?? this.quantity);

  double get lineTotal => product.price * quantity;
}

class CartState {
  final List<CartLine> lines;
  const CartState(this.lines);

  int get count => lines.length;
  double get total => lines.fold(0, (sum, l) => sum + l.lineTotal);
  double get totalQuantity =>
      lines.fold(0.0, (sum, l) => sum + l.quantity);

  CartLine? lineFor(int productId) {
    for (final l in lines) {
      if (l.product.id == productId) return l;
    }
    return null;
  }
}

final cartProvider = StateNotifierProvider<CartController, CartState>((ref) {
  return CartController();
});

class CartController extends StateNotifier<CartState> {
  CartController() : super(const CartState([]));

  void add(Product product, {double quantity = 1}) {
    final existing = state.lineFor(product.id);
    if (existing == null) {
      state = CartState([...state.lines, CartLine(product: product, quantity: quantity)]);
    } else {
      _updateQty(product.id, existing.quantity + quantity);
    }
  }

  void setQuantity(int productId, double quantity) {
    if (quantity <= 0) {
      remove(productId);
      return;
    }
    _updateQty(productId, quantity);
  }

  void increment(int productId) {
    final existing = state.lineFor(productId);
    if (existing == null) return;
    _updateQty(productId, existing.quantity + 1);
  }

  void decrement(int productId) {
    final existing = state.lineFor(productId);
    if (existing == null) return;
    final next = existing.quantity - 1;
    if (next <= 0) {
      remove(productId);
    } else {
      _updateQty(productId, next);
    }
  }

  void remove(int productId) {
    state = CartState([
      for (final l in state.lines)
        if (l.product.id != productId) l,
    ]);
  }

  void clear() => state = const CartState([]);

  void _updateQty(int productId, double quantity) {
    state = CartState([
      for (final l in state.lines)
        if (l.product.id == productId) l.copyWith(quantity: quantity) else l,
    ]);
  }
}
