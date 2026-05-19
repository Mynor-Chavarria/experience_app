import '../models/onboarding_page_model.dart';
import '../models/interest_model.dart';

abstract class OnboardingLocalDatasource {
  List<OnboardingPageModel> getOnboardingPages();
  List<InterestModel> getInterests();
}

class OnboardingLocalDatasourceImpl implements OnboardingLocalDatasource {
  @override
  List<OnboardingPageModel> getOnboardingPages() {
    return const [
      OnboardingPageModel(
        imageAsset: '',
        title: 'Create a prototype in just a few minutes',
        description:
            'Enjoy these pre-made components and worry only about creating the best product ever.',
      ),
      OnboardingPageModel(
        imageAsset: '',
        title: 'Design with ease',
        description:
            'Use powerful tools to build stunning UI/UX experiences effortlessly.',
      ),
      OnboardingPageModel(
        imageAsset: '',
        title: 'Ship faster',
        description:
            'From idea to production in record time with our ready-to-use templates.',
      ),
    ];
  }

  @override
  List<InterestModel> getInterests() {
    return const [
      InterestModel(id: '1', name: 'User Interface'),
      InterestModel(id: '2', name: 'User Experience'),
      InterestModel(id: '3', name: 'User Research'),
      InterestModel(id: '4', name: 'UX Writing'),
      InterestModel(id: '5', name: 'User Testing'),
      InterestModel(id: '6', name: 'Service Design'),
      InterestModel(id: '7', name: 'Strategy'),
      InterestModel(id: '8', name: 'Design Systems'),
    ];
  }
}
