/// Something the user cares about (e.g. "Price") and how much it matters.
class Criterion {
  const Criterion({required this.id, required this.name, required this.weight});

  /// Stable identifier. Ratings refer to criteria by id.
  final String id;

  /// Name exactly as typed. Use `NameRules.clean` before showing it in results.
  final String name;

  /// Importance in percent (5–100, in 5% steps). All weights total 100.
  final int weight;

  Criterion copyWith({String? name, int? weight}) =>
      Criterion(id: id, name: name ?? this.name, weight: weight ?? this.weight);

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'weight': weight};

  factory Criterion.fromJson(Map<String, Object?> json) => Criterion(
        id: json['id']! as String,
        name: json['name']! as String,
        weight: json['weight']! as int,
      );

  @override
  bool operator ==(Object other) =>
      other is Criterion && other.id == id && other.name == name && other.weight == weight;

  @override
  int get hashCode => Object.hash(id, name, weight);

  @override
  String toString() => 'Criterion($id, "$name", $weight%)';
}
