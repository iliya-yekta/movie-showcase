import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/core/error/app_failure.dart';
import 'package:movie_showcase/features/account/data/datasources/account_local_data_source.dart';

class _FakeStringBundle extends CachingAssetBundle {
  _FakeStringBundle(this._content);

  final String _content;

  @override
  Future<ByteData> load(String key) async {
    return ByteData.view(Uint8List.fromList(_content.codeUnits).buffer);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AccountLocalDataSource', () {
    test(
      'bundled JSON contains the seed demo account as a domain Account',
      () async {
        final accounts = await AccountLocalDataSource().loadSeedAccounts();

        // `List<AccountModel>` is a `List<Account>` — domain fields below work directly.
        expect(accounts, isNotEmpty);

        final demo = accounts.firstWhere((item) => item.id == 'acc-1');
        expect(demo.name, 'Demo Viewer');
        expect(demo.email, 'demo@movies.com');
        expect(demo.favoriteIds, contains('t01'));
        expect(demo.watchlistIds, contains('t03'));
      },
    );

    test('JSON without an accounts array yields an empty list', () async {
      final dataSource = AccountLocalDataSource(
        bundle: _FakeStringBundle('{"titles": []}'),
      );

      expect(await dataSource.loadSeedAccounts(), isEmpty);
    });

    test('malformed JSON throws ParsingFailure', () {
      final dataSource = AccountLocalDataSource(
        bundle: _FakeStringBundle('not json at all'),
      );

      expect(dataSource.loadSeedAccounts(), throwsA(isA<ParsingFailure>()));
    });
  });
}
