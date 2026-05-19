import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/onboarding_local_datasource.dart';
import '../../data/repositories/onboarding_repository_impl.dart';
import '../../domain/entities/onboarding_page_entity.dart';
import '../../domain/usecases/get_onboarding_pages_usecase.dart';

// ---------- infraestructura ----------
final onboardingDatasourceProvider = Provider<OnboardingLocalDatasource>(
  (_) => OnboardingLocalDatasourceImpl(),
);

final onboardingRepositoryProvider = Provider<OnboardingRepositoryImpl>(
  (ref) => OnboardingRepositoryImpl(ref.watch(onboardingDatasourceProvider)),
);

final getOnboardingPagesUsecaseProvider = Provider<GetOnboardingPagesUsecase>(
  (ref) => GetOnboardingPagesUsecase(ref.watch(onboardingRepositoryProvider)),
);

// ---------- estado de la pantalla ----------
class OnboardingNotifier extends Notifier<int> {
  @override
  int build() => 0; // índice de página actual

  void nextPage(int totalPages) {
    if (state < totalPages - 1) state++;
  }

  void goToPage(int index) => state = index;
}

final onboardingNotifierProvider =
    NotifierProvider<OnboardingNotifier, int>(OnboardingNotifier.new);

// ---------- datos ----------
final onboardingPagesProvider = Provider<List<OnboardingPageEntity>>(
  (ref) => ref.watch(getOnboardingPagesUsecaseProvider)(),
);
