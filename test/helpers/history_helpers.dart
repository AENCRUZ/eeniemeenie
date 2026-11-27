import 'package:eeniemeenie/models/criterion.dart';
import 'package:eeniemeenie/models/decision.dart';
import 'package:eeniemeenie/models/decision_option.dart';
import 'package:eeniemeenie/storage/history_store.dart';

/// The same decision under another id and/or save time.
Decision asSaved(Decision d, {String? id, DateTime? updatedAt}) {
  final json = Map<String, Object?>.from(d.toJson());
  if (id != null) json['id'] = id;
  if (updatedAt != null) json['updatedAt'] = updatedAt.toIso8601String();
  return Decision.fromJson(json);
}

/// [count] options that all earn the same score (a tie for first place).
Decision tieOf(int count, {String id = 'tie', DateTime? at}) {
  final time = at ?? DateTime(2026, 11, 24, 10, 30);
  const names = ['Alpha', 'Beta', 'Gamma', 'Delta', 'Epsilon', 'Zeta'];
  return Decision(
    id: id,
    title: 'A tied decision',
    options: [for (var i = 0; i < count; i++) DecisionOption(id: 'o$i', name: names[i])],
    criteria: const [Criterion(id: 'c', name: 'Price', weight: 100)],
    ratings: {
      'c': {for (var i = 0; i < count; i++) 'o$i': 4},
    },
    createdAt: time,
    updatedAt: time,
  );
}

/// A [HistoryStore] that keeps everything in memory (for widget tests).
class MemoryHistoryStore implements HistoryStore {
  MemoryHistoryStore([Iterable<Decision> initial = const []]) : items = [...initial];

  final List<Decision> items;

  @override
  Future<List<Decision>> loadAll() async => [...items]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Future<void> upsert(Decision decision) async {
    final i = items.indexWhere((d) => d.id == decision.id);
    if (i >= 0) {
      items[i] = decision;
    } else {
      items.add(decision);
    }
  }

  @override
  Future<void> remove(String id) async => items.removeWhere((d) => d.id == id);
}
