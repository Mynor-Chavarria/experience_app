import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/e-commerce/domain/entities/cart_item_entity.dart';
import '../../features/e-commerce/domain/entities/product_entity.dart';

const _cartStorageKey = 'cart_items_v1';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('SharedPreferences has not been initialized.'),
);

final localStorageServiceProvider = Provider<LocalStorageService>(
  (ref) => LocalStorageService(ref.watch(sharedPreferencesProvider)),
);

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  List<CartItemEntity> getCartItems() {
    final raw = _prefs.getString(_cartStorageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(_cartItemFromMap)
          .toList(growable: false);
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCartItems(List<CartItemEntity> items) async {
    final payload = items.map(_cartItemToMap).toList(growable: false);
    await _prefs.setString(_cartStorageKey, jsonEncode(payload));
  }

  Map<String, dynamic> _cartItemToMap(CartItemEntity item) {
    return {
      'product': {
        'id': item.product.id,
        'name': item.product.name,
        'price': item.product.price,
      },
      'quantity': item.quantity,
      'colorName': item.colorName,
      'size': item.size,
    };
  }

  CartItemEntity _cartItemFromMap(Map<String, dynamic> map) {
    final productMap = (map['product'] as Map?)?.cast<String, dynamic>() ?? {};

    return CartItemEntity(
      product: ProductEntity(
        id: (productMap['id'] as String?) ?? '',
        name: (productMap['name'] as String?) ?? '',
        price: (productMap['price'] as num?)?.toDouble() ?? 0,
      ),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      colorName: (map['colorName'] as String?) ?? '',
      size: (map['size'] as String?) ?? '',
    );
  }
}
