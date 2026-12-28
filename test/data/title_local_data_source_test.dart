import 'package:flutter_test/flutter_test.dart';
import 'package:movie_showcase/data/datasources/title_local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled catalog deserializes 20 titles', () async {
    final catalog = await TitleLocalDataSource().loadCatalog();
    expect(catalog.titles, hasLength(20));
    expect(catalog.accounts, isNotEmpty);
    expect(catalog.titles.first.uid, 't01');
    expect(catalog.titles.first.poster, contains('assets/posters/t01.png'));
  });
}
