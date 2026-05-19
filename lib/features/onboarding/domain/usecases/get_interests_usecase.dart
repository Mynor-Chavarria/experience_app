import '../entities/interest_entity.dart';
import '../repositories/onboarding_repository.dart';

class GetInterestsUsecase {
  final OnboardingRepository repository;

  GetInterestsUsecase(this.repository);

  List<InterestEntity> call() => repository.getInterests();
}
