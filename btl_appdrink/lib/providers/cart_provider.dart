import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../data/sample_data.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  String _paymentMethod = 'COD';
  VoucherModel? _appliedVoucher;

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (s, i) => s + i.quantity);
  String get paymentMethod => _paymentMethod;
  VoucherModel? get appliedVoucher => _appliedVoucher;

  double get subtotal => _items.fold(0, (s, i) => s + i.totalPrice);
  double get shippingFee => _items.isEmpty ? 0 : 20000;
  double get discount {
    if (_appliedVoucher == null) return 0;
    double d = subtotal * (_appliedVoucher!.discountPercent / 100);
    if (_appliedVoucher!.maxDiscount != null && d > _appliedVoucher!.maxDiscount!) {
      d = _appliedVoucher!.maxDiscount!;
    }
    return d;
  }
  double get total => subtotal + shippingFee - discount;

  void addItem(DrinkModel drink, String size, String sugar, String ice, List<ToppingModel> toppings) {
    // Check if identical item exists
    try {
      final existing = _items.firstWhere((i) =>
      i.drink.id == drink.id &&
          i.selectedSize == size &&
          i.selectedSugar == sugar &&
          i.selectedIce == ice &&
          _compareToppings(i.selectedToppings, toppings));
      existing.quantity++;
    } catch (_) {
      _items.add(CartItem(
        cartId: const Uuid().v4(),
        drink: drink,
        selectedSize: size,
        selectedSugar: sugar,
        selectedIce: ice,
        selectedToppings: toppings,
      ));
    }
    notifyListeners();
  }

  bool _compareToppings(List<ToppingModel> t1, List<ToppingModel> t2) {
    if (t1.length != t2.length) return false;
    final ids1 = t1.map((e) => e.id).toSet();
    final ids2 = t2.map((e) => e.id).toSet();
    return ids1.difference(ids2).isEmpty;
  }

  void updateQty(String cartId, int qty) {
    if (qty <= 0) {
      _items.removeWhere((i) => i.cartId == cartId);
    } else {
      _items.firstWhere((i) => i.cartId == cartId).quantity = qty;
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _appliedVoucher = null;
    notifyListeners();
  }

  void setPaymentMethod(String m) {
    _paymentMethod = m;
    notifyListeners();
  }

  bool applyVoucher(String code) {
    // In real app, fetch from Firestore
    final v = SampleData.vouchers.where((v) => v.code == code.toUpperCase()).firstOrNull;
    if (v != null && v.isValid && subtotal >= v.minOrderValue) {
      _appliedVoucher = v;
      notifyListeners();
      return true;
    }
    return false;
  }

  void removeVoucher() {
    _appliedVoucher = null;
    notifyListeners();
  }
}
