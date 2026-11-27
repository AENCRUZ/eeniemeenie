import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_limits.dart';
import '../logic/scoring.dart';
import '../models/decision.dart';

/// Where finished decisions are kept. Everything stays on the device.
abstract class HistoryStore {
  /// Every readable decision, newest first (by `updatedAt`). Entries that
  /// cannot be read are skipped, never thrown.
  Future<List<Decision>> loadAll();

  /// Adds the decision, or replaces the saved one with the same id.
  Future<void> upsert(Decision decision);

  Future<void> remove(String id);
}

/// [HistoryStore] backed by `shared_preferences`: one JSON string per decision,
/// so one damaged entry can never hide the others.
class SharedPrefsHistoryStore implements HistoryStore {
  SharedPrefsHistoryStore({SharedPreferences? preferences}) : _preferences = preferences;

  static const String storageKey = 'eeniemeenie.history.v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async => _preferences ??= await SharedPreferences.getInstance();

  @override
  Future<List<Decision>> loadAll() async {
    final raw = (await _prefs).getStringList(storageKey) ?? const <String>[];
    final byId = <String, Decision>{};
    for (final entry in raw) {
      final decision = _tryRead(entry);
      if (decision == null) continue;
      final existing = byId[decision.id];
      if (existing == null || decision.updatedAt.isAfter(existing.updatedAt)) byId[decision.id] = decision;
    }
    return byId.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<void> upsert(Decision decision) async {
    final prefs = await _prefs;
    final raw = List<String>.of(prefs.getStringList(storageKey) ?? const <String>[]);
    final json = jsonEncode(decision.toJson());
    final index = raw.indexWhere((entry) => _idOf(entry) == decision.id);
    if (index >= 0) {
      raw[index] = json;
      // Drop any further copies with the same id (damaged data), keep the rest.
      for (var i = raw.length - 1; i > index; i--) {
        if (_idOf(raw[i]) == decision.id) raw.removeAt(i);
      }
    } else {
      raw.add(json);
    }
    await prefs.setStringList(storageKey, raw);
  }

  @override
  Future<void> remove(String id) async {
    final prefs = await _prefs;
    final raw = prefs.getStringList(storageKey) ?? const <String>[];
    await prefs.setStringList(storageKey, [
      for (final entry in raw)
        if (_idOf(entry) != id) entry,
    ]);
  }

  static String? _idOf(String raw) {
    try {
      final map = jsonDecode(raw);
      return map is Map ? map['id'] as String? : null;
    } catch (_) {
      return null;
    }
  }

  /// Reads one saved decision, or returns null (and logs) if it is damaged or
  /// no longer valid. Nothing is shown to the user.
  static Decision? _tryRead(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map) throw const FormatException('not an object');
      final decision = Decision.fromJson(Map<String, Object?>.from(map));
      final valid = decision.options.length >= AppLimits.minOptions &&
          decision.options.length <= AppLimits.maxOptions &&
          decision.criteria.length >= AppLimits.minCriteria &&
          decision.criteria.length <= AppLimits.maxCriteria &&
          decision.weightTotal == AppLimits.requiredWeightTotal &&
          decision.isFullyRated;
      if (!valid) throw const FormatException('incomplete decision');
      Scoring.rank(decision); // throws if it cannot be scored
      return decision;
    } catch (error) {
      debugPrint('History: skipped an unreadable entry ($error)');
      return null;
    }
  }
}
