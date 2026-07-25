import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  group('InMemoryKeyValueStore', () {
    test('returns null for a key that was never written', () async {
      final store = InMemoryKeyValueStore();
      expect(await store.read('missing'), isNull);
    });

    test('round-trips a written value', () async {
      final store = InMemoryKeyValueStore();
      await store.write('locale', 'tr');
      expect(await store.read('locale'), 'tr');
    });

    test('delete removes the value', () async {
      final store = InMemoryKeyValueStore();
      await store.write('locale', 'tr');
      await store.delete('locale');
      expect(await store.read('locale'), isNull);
    });
  });
}
