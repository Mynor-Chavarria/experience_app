import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasource/ecommerce_local_datasource.dart';
import '../../data/repositories/ecommerce_repository_impl.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_cart_count_usecase.dart';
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

final getCartCountUsecaseProvider = Provider<GetCartCountUsecase>(
  (ref) => GetCartCountUsecase(ref.watch(ecommerceRepositoryProvider)),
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

final cartCountProvider = Provider<int>(
  (ref) => ref.watch(getCartCountUsecaseProvider)(),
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
