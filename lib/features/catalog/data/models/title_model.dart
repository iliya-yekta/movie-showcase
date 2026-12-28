/// Layer: Data (Model / DTO)
/// Purpose: Freezed + `json_serializable` model for `Title`.
///
/// Extending the Domain entity [Title] means `TitleModel` already IS a `Title`:
/// we get JSON parsing and immutable `copyWith` without duplicating fields or
/// writing a manual field-by-field mapper.
///
/// Note on `const TitleModel._(...)`: Freezed calls this private constructor from
/// its generated subclass. Forwarding `super.uid` etc. passes every value up to
/// `Title`'s constructor as required by Dart.
///
/// Rebuild after editing fields: `dart run build_runner build`
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:movie_showcase/features/catalog/domain/entities/title.dart';

// `part` files live beside this file, so relative paths are required here.
part 'title_model.freezed.dart';
part 'title_model.g.dart';

@freezed
abstract class TitleModel extends Title with _$TitleModel {
  const TitleModel._({
    required super.uid,
    required super.title,
    required super.type,
    required super.year,
    required super.releaseDate,
    required super.rating,
    required super.voteCount,
    super.runtime,
    super.seasons,
    super.genres = const <String>[],
    super.tagline = '',
    super.overview = '',
    super.poster = '',
    super.backdrop = '',
    super.cast = const <String>[],
    super.creator = '',
    super.maturity = 'Not Rated',
    super.isPopular = false,
    super.isRecommended = false,
  });

  const factory TitleModel({
    required String uid,
    required String title,
    required String type,
    required int year,
    required String releaseDate,
    required double rating,
    required int voteCount,
    int? runtime,
    int? seasons,
    @Default(<String>[]) List<String> genres,
    @Default('') String tagline,
    @Default('') String overview,
    @Default('') String poster,
    @Default('') String backdrop,
    @Default(<String>[]) List<String> cast,
    @Default('') String creator,
    @Default('Not Rated') String maturity,
    @Default(false) bool isPopular,
    @Default(false) bool isRecommended,
  }) = _TitleModel;

  factory TitleModel.fromJson(Map<String, dynamic> json) =>
      _$TitleModelFromJson(json);
}
