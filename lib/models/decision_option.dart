/// One alternative the user is choosing between (e.g. "Ultrabook").
///
/// Named `DecisionOption` rather than `Option` to avoid clashing with common
/// Dart/Flutter names.
class DecisionOption {
  const DecisionOption({required this.id, required this.name});

  /// Stable identifier. Ratings refer to options by id, so renaming an option
  /// never loses its ratings.
  final String id;

  /// Name exactly as typed. Use `NameRules.clean` before showing it in results.
  final String name;

  DecisionOption copyWith({String? name}) => DecisionOption(id: id, name: name ?? this.name);

  Map<String, Object?> toJson() => {'id': id, 'name': name};

  factory DecisionOption.fromJson(Map<String, Object?> json) => DecisionOption(
        id: json['id']! as String,
        name: json['name']! as String,
      );

  @override
  bool operator ==(Object other) => other is DecisionOption && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'DecisionOption($id, "$name")';
}
