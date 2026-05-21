import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/interest_entity.dart';

part 'interest_model.freezed.dart';
part 'interest_model.g.dart';

@freezed
class InterestModel with _$InterestModel {
  const factory InterestModel({
    required String id,
    required String name,
    @Default(false) bool isSelected,
  }) = _InterestModel;

  factory InterestModel.fromJson(Map<String, dynamic> json) =>
      _$InterestModelFromJson(json);
}

extension InterestModelX on InterestModel {
  InterestEntity toEntity() => InterestEntity(
        id: id,
        name: name,
        isSelected: isSelected,
      );
}
