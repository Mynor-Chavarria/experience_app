import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/interest_entity.dart';
import '../../domain/usecases/get_interests_usecase.dart';
import 'onboarding_provider.dart';

final getInterestsUsecaseProvider = Provider<GetInterestsUsecase>(
  (ref) => GetInterestsUsecase(ref.watch(onboardingRepositoryProvider)),
);
class InterestsNotifier extends Notifier<List<InterestEntity>> {
  @override
  List<InterestEntity> build() {
    return ref.watch(getInterestsUsecaseProvider)();
  }

  void toggle(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(isSelected: !item.isSelected) else item
    ];
  }

  List<InterestEntity> get selected =>
      state.where((i) => i.isSelected).toList();
}

final interestsNotifierProvider =
    NotifierProvider<InterestsNotifier, List<InterestEntity>>(
      InterestsNotifier.new,
    );
