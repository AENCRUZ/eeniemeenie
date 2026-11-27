import 'dart:convert';

import 'package:eeniemeenie/state/history_state.dart';
import 'package:eeniemeenie/storage/history_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/history_helpers.dart';
import '../helpers/sample_decisions.dart';

void main() {
  const key = SharedPrefsHistoryStore.storageKey;

  Future<SharedPrefsHistoryStore> storeWith(List<String> raw) async {
    SharedPreferences.setMockInitialValues({if (raw.isNotEmpty) key: raw});
    return SharedPrefsHistoryStore(preferences: await SharedPreferences.getInstance());
  }

  group('saving', () {
    test('a decision survives a round trip', () async {
      final store = await storeWith([]);
      await store.upsert(mainExample());
      final loaded = await store.loadAll();
      expect(loaded, hasLength(1));
      expect(loaded.single.title, 'Which laptop to buy?');
      expect(loaded.single.ratings, mainExample().ratings);
    });

    test('saving the same decision id again updates it and never duplicates', () async {
      final store = await storeWith([]);
      final first = mainExample();
      await store.upsert(first);

      // The user goes back, changes a weight and returns to Results.
      final changed = asSaved(adjustedExample(), id: first.id, updatedAt: DateTime(2026, 11, 25));
      await store.upsert(changed);
      await store.upsert(changed);

      final loaded = await store.loadAll();
      expect(loaded, hasLength(1));
      expect(loaded.single.criteria.length, 4);
      expect(loaded.single.updatedAt, DateTime(2026, 11, 25));
    });

    test('different decision ids are kept as separate entries', () async {
      final store = await storeWith([]);
      await store.upsert(asSaved(mainExample(), id: 'a'));
      await store.upsert(asSaved(mainExample(), id: 'b'));
      expect(await store.loadAll(), hasLength(2));
    });

    test('newest first by updatedAt', () async {
      final store = await storeWith([]);
      await store.upsert(asSaved(mainExample(), id: 'old', updatedAt: DateTime(2026, 10, 30)));
      await store.upsert(asSaved(mainExample(), id: 'new', updatedAt: DateTime(2026, 11, 24)));
      await store.upsert(asSaved(mainExample(), id: 'mid', updatedAt: DateTime(2026, 11, 12)));
      expect([for (final d in await store.loadAll()) d.id], ['new', 'mid', 'old']);
    });

    test('remove deletes only that decision', () async {
      final store = await storeWith([]);
      await store.upsert(asSaved(mainExample(), id: 'a'));
      await store.upsert(asSaved(mainExample(), id: 'b'));
      await store.remove('a');
      expect([for (final d in await store.loadAll()) d.id], ['b']);
    });
  });

  group('unreadable data', () {
    String good(String id) => jsonEncode(asSaved(mainExample(), id: id).toJson());

    test('damaged entries are skipped and the others kept', () async {
      final store = await storeWith([
        good('a'),
        'not json at all',
        '{"id": "x"}', // missing fields
        jsonEncode([1, 2, 3]), // wrong shape
        good('b'),
      ]);
      expect({for (final d in await store.loadAll()) d.id}, {'a', 'b'});
    });

    test('an entry that is not fully rated is skipped', () async {
      final unrated = laptopDecision({'price': 100}, rated: false);
      final store = await storeWith([jsonEncode(unrated.toJson()), good('a')]);
      expect([for (final d in await store.loadAll()) d.id], ['a']);
    });

    test('nothing readable gives an empty list (empty state), no crash', () async {
      final store = await storeWith(['garbage', '{}', '[]']);
      expect(await store.loadAll(), isEmpty);
    });

    test('saving keeps unreadable entries untouched', () async {
      final store = await storeWith(['garbage']);
      await store.upsert(mainExample());
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList(key), contains('garbage'));
      expect(await store.loadAll(), hasLength(1));
    });
  });

  group('HistoryState', () {
    test('saving twice with the same id leaves one entry', () async {
      final state = HistoryState(MemoryHistoryStore());
      await state.load();
      expect(await state.save(mainExample()), isTrue);
      expect(await state.save(mainExample()), isTrue);
      expect(state.entries, hasLength(1));
      expect(state.contains(mainExample().id), isTrue);
    });

    test('delete removes the entry', () async {
      final state = HistoryState(MemoryHistoryStore([mainExample()]));
      await state.load();
      expect(state.entries, hasLength(1));
      await state.delete(mainExample().id);
      expect(state.entries, isEmpty);
    });
  });
}
