import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/local_storage/local_storage_service.dart';
import '../../data/datasource/ecommerce_firestore_datasource.dart';
import '../../data/datasource/ecommerce_local_datasource.dart';
import '../../data/repositories/ecommerce_repository_impl.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/get_home_banners_usecase.dart';
import '../../domain/usecases/get_perfect_for_you_products_usecase.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/get_summer_products_usecase.dart';

final firestoreProvider = Provider<FirebaseFirestore>((_) {
  return FirebaseFirestore.instance;
});

final ecommerceLocalDatasourceProvider = Provider<EcommerceLocalDatasource>(
  (_) => EcommerceLocalDatasourceImpl(),
);

final ecommerceFirestoreDatasourceProvider =
    Provider<EcommerceFirestoreDatasource>(
      (ref) => EcommerceFirestoreDatasourceImpl(ref.watch(firestoreProvider)),
    );

final ecommerceRepositoryProvider = Provider<EcommerceRepositoryImpl>(
  (ref) => EcommerceRepositoryImpl(
    localDatasource: ref.watch(ecommerceLocalDatasourceProvider),
    firestoreDatasource: ref.watch(ecommerceFirestoreDatasourceProvider),
  ),
);

final getHomeBannersUsecaseProvider = Provider<GetHomeBannersUsecase>(
  (ref) => GetHomeBannersUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final getCategoriesUsecaseProvider = Provider<GetCategoriesUsecase>(
  (ref) => GetCategoriesUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final getProductsUsecaseProvider = Provider<GetProductsUsecase>(
  (ref) => GetProductsUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final getPerfectForYouProductsUsecaseProvider =
    Provider<GetPerfectForYouProductsUsecase>(
      (ref) => GetPerfectForYouProductsUsecase(
        ref.watch(ecommerceRepositoryProvider),
      ),
    );

final getSummerProductsUsecaseProvider = Provider<GetSummerProductsUsecase>(
  (ref) => GetSummerProductsUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final homeBannersProvider = Provider<List<BannerEntity>>(
  (ref) => ref.watch(getHomeBannersUsecaseProvider)(),
);

final categoriesProvider = FutureProvider<List<CategoryEntity>>(
  (ref) => ref.watch(getCategoriesUsecaseProvider)(),
);

final selectedCategoryIdProvider = StateProvider<String?>((_) => null);

final productsProvider = FutureProvider<List<ProductEntity>>((ref) {
  final selectedCategoryId = ref.watch(selectedCategoryIdProvider);

  return ref.watch(getProductsUsecaseProvider)(categoryId: selectedCategoryId);
});

final perfectForYouProductsProvider = FutureProvider<List<ProductEntity>>(
  (ref) => ref.watch(getPerfectForYouProductsUsecaseProvider)(),
);

final summerProductsProvider = FutureProvider<List<ProductEntity>>(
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
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + 1,
      );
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
    updated[index] = updated[index].copyWith(
      quantity: updated[index].quantity + 1,
    );
    _setAndPersist(updated);
  }

  void decrement(int index) {
    final updated = List<CartItemEntity>.from(state);
    if (updated[index].quantity <= 1) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity - 1,
      );
    }
    _setAndPersist(updated);
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemEntity>>(
  CartNotifier.new,
);

final cartTotalProvider = Provider<double>(
  (ref) => ref
      .watch(cartProvider)
      .fold(0.0, (total, item) => total + item.totalPrice),
);

final cartItemsCountProvider = Provider<int>(
  (ref) =>
      ref.watch(cartProvider).fold(0, (total, item) => total + item.quantity),
);
