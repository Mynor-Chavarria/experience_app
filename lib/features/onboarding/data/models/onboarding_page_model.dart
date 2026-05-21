import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/onboarding_page_entity.dart';

part 'onboarding_page_model.freezed.dart';
part 'onboarding_page_model.g.dart';

@freezed
class OnboardingPageModel with _$OnboardingPageModel {
  const factory OnboardingPageModel({
    required String imageAsset,
    required String title,
    required String description,
  }) = _OnboardingPageModel;

  factory OnboardingPageModel.fromJson(Map<String, dynamic> json) =>
      _$OnboardingPageModelFromJson(json);
}

extension OnboardingPageModelX on OnboardingPageModel {
  OnboardingPageEntity toEntity() => OnboardingPageEntity(
        imageAsset: imageAsset,
        title: title,
        description: description,
      );
}
