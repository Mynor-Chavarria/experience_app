import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/local_storage/local_storage_service.dart';
import '../../data/datasource/ecommerce_local_datasource.dart';
import '../../data/repositories/ecommerce_repository_impl.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_home_banners_usecase.dart';
import '../../domain/usecases/get_perfect_for_you_products_usecase.dart';
import '../../domain/usecases/get_summer_products_usecase.dart';

final ecommerceDatasourceProvider = Provider<EcommerceLocalDatasource>(
  (_) => EcommerceLocalDatasourceImpl(),
);

final ecommerceRepositoryProvider = Provider<EcommerceRepositoryImpl>(
  (ref) => EcommerceRepositoryImpl(ref.watch(ecommerceDatasourceProvider)),
);

final getHomeBannersUsecaseProvider = Provider<GetHomeBannersUsecase>(
  (ref) => GetHomeBannersUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final getPerfectForYouProductsUsecaseProvider =
    Provider<GetPerfectForYouProductsUsecase>(
      (ref) =>
          GetPerfectForYouProductsUsecase(ref.watch(ecommerceRepositoryProvider)),
    );

final getSummerProductsUsecaseProvider = Provider<GetSummerProductsUsecase>(
  (ref) => GetSummerProductsUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final homeBannersProvider = Provider<List<BannerEntity>>(
  (ref) => ref.watch(getHomeBannersUsecaseProvider)(),
);

final perfectForYouProductsProvider = Provider<List<ProductEntity>>(
  (ref) => ref.watch(getPerfectForYouProductsUsecaseProvider)(),
);

final summerProductsProvider = Provider<List<ProductEntity>>(
  (ref) => ref.watch(getSummerProductsUsecaseProvider)(),
);

class BannerIndexNotifier extends Notifier<int> {
  @override
  int build() => 1;

  void setIndex(int index) => state = index;
}

final bannerIndexProvider = NotifierProvider<BannerIndexNotifier, int>(
  BannerIndexNotifier.new,
);

class HomeTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final homeTabProvider = NotifierProvider<HomeTabNotifier, int>(
  HomeTabNotifier.new,
);

// ── Cart ──────────────────────────────────────────────────────────────────────

class CartNotifier extends Notifier<List<CartItemEntity>> {
  @override
  List<CartItemEntity> build() =>
      ref.watch(localStorageServiceProvider).getCartItems();

  void _setAndPersist(List<CartItemEntity> updated) {
    state = updated;
    unawaited(ref.read(localStorageServiceProvider).saveCartItems(updated));
  }

  void addItem(CartItemEntity item) {
    final index = state.indexWhere(
      (e) =>
          e.product.id == item.product.id &&
          e.colorName == item.colorName &&
          e.size == item.size,
    );
    if (index >= 0) {
      final updated = List<CartItemEntity>.from(state);
      updated[index] =
          updated[index].copyWith(quantity: updated[index].quantity + 1);
      _setAndPersist(updated);
    } else {
      _setAndPersist([...state, item]);
    }
  }

  void removeItem(int index) {
    final updated = List<CartItemEntity>.from(state);
    updated.removeAt(index);
    _setAndPersist(updated);
  }

  void increment(int index) {
    final updated = List<CartItemEntity>.from(state);
    updated[index] = updated[index].copyWith(quantity: updated[index].quantity + 1);
    _setAndPersist(updated);
  }

  void decrement(int index) {
    final updated = List<CartItemEntity>.from(state);
    if (updated[index].quantity <= 1) {
      updated.removeAt(index);
    } else {
      updated[index] =
          updated[index].copyWith(quantity: updated[index].quantity - 1);
    }
    _setAndPersist(updated);
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemEntity>>(
  CartNotifier.new,
);

final cartTotalProvider = Provider<double>(
  (ref) => ref.watch(cartProvider).fold(0.0, (sum, item) => sum + item.totalPrice),
);

final cartItemsCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity),
);
