import '../../domain/entities/onboarding_page_entity.dart';
import '../../domain/entities/interest_entity.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_local_datasource.dart';
import '../models/interest_model.dart';
import '../models/onboarding_page_model.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  final OnboardingLocalDatasource datasource;

  OnboardingRepositoryImpl(this.datasource);

  @override
  List<OnboardingPageEntity> getOnboardingPages() =>
      datasource
        .getOnboardingPages()
        .map((model) => model.toEntity())
        .toList();

  @override
    List<InterestEntity> getInterests() =>
      datasource.getInterests().map((model) => model.toEntity()).toList();
}
