import '../entities/onboarding_page_entity.dart';
import '../entities/interest_entity.dart';

abstract class OnboardingRepository {
  List<OnboardingPageEntity> getOnboardingPages();
  List<InterestEntity> getInterests();
}
