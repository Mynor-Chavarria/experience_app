import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../../../core/cloudinary/cloudinary_image_upload_service.dart';
import '../../../../core/firebase/firebase_providers.dart';
import '../../../../core/local_storage/local_storage_service.dart';
import '../../data/datasource/ecommerce_firestore_datasource.dart';
import '../../data/datasource/ecommerce_local_datasource.dart';
import '../../data/repositories/ecommerce_repository_impl.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/create_category_usecase.dart';
import '../../domain/usecases/create_product_usecase.dart';
import '../../domain/usecases/delete_category_usecase.dart';
import '../../domain/usecases/delete_product_usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import '../../domain/usecases/get_home_banners_usecase.dart';
import '../../domain/usecases/get_perfect_for_you_products_usecase.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/get_summer_products_usecase.dart';
import '../../domain/usecases/update_category_usecase.dart';
import '../../domain/usecases/update_product_usecase.dart';

final ecommerceLocalDatasourceProvider = Provider<EcommerceLocalDatasource>(
  (_) => EcommerceLocalDatasourceImpl(),
);

final dioProvider = Provider<Dio>((_) => Dio());

final cloudinaryImageUploadServiceProvider =
    Provider<CloudinaryImageUploadService>(
      (ref) => CloudinaryImageUploadService(ref.watch(dioProvider)),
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

final createCategoryUsecaseProvider = Provider<CreateCategoryUsecase>(
  (ref) => CreateCategoryUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final updateCategoryUsecaseProvider = Provider<UpdateCategoryUsecase>(
  (ref) => UpdateCategoryUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final deleteCategoryUsecaseProvider = Provider<DeleteCategoryUsecase>(
  (ref) => DeleteCategoryUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final createProductUsecaseProvider = Provider<CreateProductUsecase>(
  (ref) => CreateProductUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final updateProductUsecaseProvider = Provider<UpdateProductUsecase>(
  (ref) => UpdateProductUsecase(ref.watch(ecommerceRepositoryProvider)),
);

final deleteProductUsecaseProvider = Provider<DeleteProductUsecase>(
  (ref) => DeleteProductUsecase(ref.watch(ecommerceRepositoryProvider)),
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

class AdminCatalogController extends AsyncNotifier<void> {
  @override
  void build() {}

  Future<bool> createCategory({required String name}) {
    return _run(() => ref.read(createCategoryUsecaseProvider)(name: name));
  }

  Future<bool> updateCategory({required String id, required String name}) {
    return _run(
      () => ref.read(updateCategoryUsecaseProvider)(id: id, name: name),
    );
  }

  Future<bool> deleteCategory(String id) {
    return _run(() => ref.read(deleteCategoryUsecaseProvider)(id));
  }

  String createProductId() {
    return ref.read(ecommerceRepositoryProvider).createProductId();
  }

  Future<bool> createProduct({
    required String id,
    required String name,
    required double price,
    required String image,
    required String categoryId,
  }) {
    return _run(
      () => ref.read(createProductUsecaseProvider)(
        id: id,
        name: name,
        price: price,
        image: image,
        categoryId: categoryId,
      ),
    );
  }

  Future<bool> updateProduct({
    required String id,
    required String name,
    required double price,
    required String image,
    required String categoryId,
  }) {
    return _run(
      () => ref.read(updateProductUsecaseProvider)(
        id: id,
        name: name,
        price: price,
        image: image,
        categoryId: categoryId,
      ),
    );
  }

  Future<bool> deleteProduct(String id) {
    return _run(() => ref.read(deleteProductUsecaseProvider)(id));
  }

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);

    if (!state.hasError) {
      ref
        ..invalidate(categoriesProvider)
        ..invalidate(productsProvider)
        ..invalidate(perfectForYouProductsProvider)
        ..invalidate(summerProductsProvider);
    }

    return !state.hasError;
  }
}

final adminCatalogControllerProvider =
    AsyncNotifierProvider<AdminCatalogController, void>(
      AdminCatalogController.new,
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

  void clear() => _setAndPersist(const []);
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
