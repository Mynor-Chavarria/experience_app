import 'package:freezed_annotation/freezed_annotation.dart';

part 'interest_entity.freezed.dart';

@freezed
class InterestEntity with _$InterestEntity {
  const factory InterestEntity({
    required String id,
    required String name,
    @Default(false) bool isSelected,
  }) = _InterestEntity;
}
