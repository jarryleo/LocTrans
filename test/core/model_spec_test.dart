import 'package:flutter_test/flutter_test.dart';
import 'package:loctrans/core/model_spec.dart';

void main() {
  test('every catalog model is downloadable and verifiable', () {
    expect(ModelCatalog.models, isNotEmpty);
    expect(ModelCatalog.defaultModel, same(ModelCatalog.models.first));

    final ids = <String>{};
    for (final spec in ModelCatalog.models) {
      expect(ids.add(spec.id), isTrue, reason: '${spec.id} is listed twice');
      expect(spec.displayName, isNotEmpty);
      expect(spec.summary, isNotEmpty);

      // `file/view` pages are HTML, so only `resolve` links can be downloaded.
      expect(spec.url, startsWith('https://'), reason: spec.id);
      expect(spec.url, contains('/resolve/'), reason: spec.id);
      expect(spec.url, endsWith('.gguf'), reason: spec.id);

      expect(spec.sizeBytes, greaterThan(0), reason: spec.id);
      expect(spec.sha256, matches(RegExp(r'^[0-9a-f]{64}$')), reason: spec.id);
    }
  });

  test('orders the catalogue by file size for settings', () {
    final sorted = ModelCatalog.bySize;
    expect(sorted, hasLength(ModelCatalog.models.length));
    expect(sorted.toSet(), ModelCatalog.models.toSet());

    for (var i = 1; i < sorted.length; i++) {
      expect(
        sorted[i].sizeBytes,
        greaterThanOrEqualTo(sorted[i - 1].sizeBytes),
        reason: '${sorted[i].id} is listed above ${sorted[i - 1].id}',
      );
    }
    // The smallest file, and the default, comes first.
    expect(sorted.first, same(ModelCatalog.defaultModel));
  });

  test('resolves a saved id, and falls back to the default for an unknown one', () {
    expect(ModelCatalog.resolve(ModelCatalog.minicpm5_1b.id), same(ModelCatalog.minicpm5_1b));
    expect(ModelCatalog.resolve(null), same(ModelCatalog.defaultModel));
    expect(ModelCatalog.resolve('removed-model'), same(ModelCatalog.defaultModel));
  });
}
