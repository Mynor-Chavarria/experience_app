import '../../domain/entities/onboarding_page_entity.dart';

class OnboardingPageModel extends OnboardingPageEntity {
  const OnboardingPageModel({
    required super.imageAsset,
    required super.title,
    required super.description,
  });

  factory OnboardingPageModel.fromJson(Map<String, dynamic> json) {
    return OnboardingPageModel(
      imageAsset: json['imageAsset'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
    );
  }
}
