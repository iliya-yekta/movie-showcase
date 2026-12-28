import 'package:freezed_annotation/freezed_annotation.dart';

part 'title_model.freezed.dart';
part 'title_model.g.dart';

@freezed
abstract class TitleModel with _$TitleModel {
  const TitleModel._();

  const factory TitleModel({
    required String uid,
    required String title,
    required String type,
    required int year,
    @JsonKey(name: 'releaseDate') required String releaseDate,
    required double rating,
    @JsonKey(name: 'voteCount') required int voteCount,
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

  factory TitleModel.fromJson(Map<String, dynamic> json) => _$TitleModelFromJson(json);
}
