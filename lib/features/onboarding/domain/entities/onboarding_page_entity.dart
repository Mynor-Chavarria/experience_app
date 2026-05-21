import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_page_entity.freezed.dart';

@freezed
class OnboardingPageEntity with _$OnboardingPageEntity {
  const factory OnboardingPageEntity({
    required String imageAsset,
    required String title,
    required String description,
  }) = _OnboardingPageEntity;
}
