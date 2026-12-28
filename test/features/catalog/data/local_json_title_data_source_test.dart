import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/catalog/data/datasources/local_json_title_data_source.dart';
import 'package:movie_showcase/features/catalog/data/models/title_model.dart';

/// Fake [AssetBundle] that serves fixed text instead of reading real files —
/// lets us test malformed/missing JSON without touching `assets/`.
class _FakeStringBundle extends CachingAssetBundle {
  _FakeStringBundle(this._content);

  final String? _content;

  @override
  Future<ByteData> load(String key) async {
    final content = _content;
    if (content == null) {
      throw StateError('Unable to load asset: $key');
    }
    return ByteData.view(Uint8List.fromList(content.codeUnits).buffer);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalJsonTitleDataSource', () {
    test(
      'bundled catalog deserializes 20 TitleModels that are Titles',
      () async {
        final titles = await LocalJsonTitleDataSource().loadTitles();

        // `List<TitleModel>` is a `List<Title>` — Domain getters below come
        // straight from the `Title` superclass with no mapper needed.
        expect(titles, hasLength(20));

        final first = titles.first;
        expect(first.uid, 't01');
        expect(first.poster, contains('assets/posters/t01.png'));
        expect(first.backdrop, contains('assets/backdrops/t01.png'));

        // Domain getters from `Title` are inherited by `TitleModel` for free.
        expect(first.isSeries, isFalse);
        expect(first.kindLabel, 'MOVIE');
        final series = titles.firstWhere((item) => item.type == 'series');
        expect(series.isSeries, isTrue);
        expect(series.kindLabel, 'SERIES');
        expect(series.creatorRoleLabel, 'Creator');
      },
    );

    test(
      'TitleModel round-trips to and from JSON via json_serializable',
      () async {
        final titles = await LocalJsonTitleDataSource().loadTitles();
        final original = titles.first;

        final encoded = original.toJson();
        final decoded = TitleModel.fromJson(encoded);

        expect(decoded, original);
        expect(decoded.uid, original.uid);
        expect(decoded.genres, original.genres);
      },
    );

    test(
      'malformed JSON throws a typed ParsingFailure instead of raw error',
      () {
        final dataSource = LocalJsonTitleDataSource(
          bundle: _FakeStringBundle('{ "titles": [ broken json'),
        );

        expect(dataSource.loadTitles(), throwsA(isA<ParsingFailure>()));
      },
    );

    test('missing asset throws a typed ParsingFailure', () {
      final dataSource = LocalJsonTitleDataSource(
        bundle: _FakeStringBundle(null),
      );

      expect(dataSource.loadTitles(), throwsA(isA<ParsingFailure>()));
    });
  });
}
