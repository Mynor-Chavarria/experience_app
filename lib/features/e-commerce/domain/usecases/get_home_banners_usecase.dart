import '../entities/banner_entity.dart';
import '../repositories/ecommerce_repository.dart';

class GetHomeBannersUsecase {
  final EcommerceRepository repository;

  GetHomeBannersUsecase(this.repository);

  List<BannerEntity> call() => repository.getHomeBanners();
}
