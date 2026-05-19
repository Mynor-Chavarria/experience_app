import '../../domain/entities/interest_entity.dart';

class InterestModel extends InterestEntity {
  const InterestModel({
    required super.id,
    required super.name,
    super.isSelected = false,
  });

  factory InterestModel.fromJson(Map<String, dynamic> json) {
    return InterestModel(
      id: json['id'] as String,
      name: json['name'] as String,
      isSelected: (json['isSelected'] as bool?) ?? false,
    );
  }
}
