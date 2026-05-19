import '../../domain/entities/onboarding_page_entity.dart';
import '../../domain/entities/interest_entity.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_local_datasource.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  final OnboardingLocalDatasource datasource;

  OnboardingRepositoryImpl(this.datasource);

  @override
  List<OnboardingPageEntity> getOnboardingPages() =>
      datasource.getOnboardingPages();

  @override
  List<InterestEntity> getInterests() => datasource.getInterests();
}
