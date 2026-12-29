import 'package:flutter_test/flutter_test.dart';

import 'package:movie_showcase/features/title/domain/entities/title.dart';
import 'package:movie_showcase/features/title/domain/repositories/title_repository.dart';
import 'package:movie_showcase/features/title/domain/usecases/get_title_by_uid.dart';

import '../../../../helpers/test_data.dart';

class _FakeTitleRepository implements TitleRepository {
  const _FakeTitleRepository(this.title);

  final Title? title;

  @override
  Future<Title?> getByUid(String uid) async =>
      title != null && title!.uid == uid ? title : null;
}

void main() {
  test('GetTitleByUidUseCase returns the matching title or null', () async {
    final empty = GetTitleByUidUseCase(const _FakeTitleRepository(null));
    expect(await empty('missing'), isNull);

    final found = GetTitleByUidUseCase(
      _FakeTitleRepository(testTitleModel(uid: 't01', title: 'Horizon')),
    );
    expect((await found('t01'))?.title, 'Horizon');
    expect(await found('t99'), isNull);
  });
}
