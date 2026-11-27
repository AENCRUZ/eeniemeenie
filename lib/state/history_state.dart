import 'package:flutter/foundation.dart';

import '../logic/scoring.dart';
import '../models/decision.dart';
import '../storage/history_store.dart';

/// A saved decision with its ranking (recomputed on the device when loaded).
class HistoryEntry {
  HistoryEntry(this.decision) : ranking = Scoring.rank(decision);

  final Decision decision;
  final RankingResult ranking;
}

/// The saved History (Provider). Newest first.
class HistoryState extends ChangeNotifier {
  HistoryState(this._store);

  final HistoryStore _store;

  List<HistoryEntry> _entries = const [];
  bool _loaded = false;

  List<HistoryEntry> get entries => _entries;
  bool get isLoaded => _loaded;

  bool contains(String id) => _entries.any((e) => e.decision.id == id);

  HistoryEntry? byId(String id) {
    for (final e in _entries) {
      if (e.decision.id == id) return e;
    }
    return null;
  }

  Future<void> load() async {
    await _refresh();
    _loaded = true;
    notifyListeners();
  }

  /// Saves by decision id: the same decision is updated, never duplicated.
  /// Returns false (and logs) if the device could not store it.
  Future<bool> save(Decision decision) async {
    try {
      await _store.upsert(decision);
      await _refresh();
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('History: could not save ($error)');
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _store.remove(id);
      await _refresh();
      notifyListeners();
      return true;
    } catch (error) {
      debugPrint('History: could not delete ($error)');
      return false;
    }
  }

  Future<void> _refresh() async {
    try {
      _entries = [for (final d in await _store.loadAll()) HistoryEntry(d)];
    } catch (error) {
      debugPrint('History: could not load ($error)');
      _entries = const [];
    }
  }
}
