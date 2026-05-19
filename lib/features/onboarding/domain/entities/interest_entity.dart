class InterestEntity {
  final String id;
  final String name;
  final bool isSelected;

  const InterestEntity({
    required this.id,
    required this.name,
    this.isSelected = false,
  });

  InterestEntity copyWith({bool? isSelected}) {
    return InterestEntity(
      id: id,
      name: name,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
