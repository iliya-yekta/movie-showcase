// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TitleModel _$TitleModelFromJson(Map<String, dynamic> json) => _TitleModel(
  uid: json['uid'] as String,
  title: json['title'] as String,
  type: json['type'] as String,
  year: (json['year'] as num).toInt(),
  releaseDate: json['releaseDate'] as String,
  rating: (json['rating'] as num).toDouble(),
  voteCount: (json['voteCount'] as num).toInt(),
  runtime: (json['runtime'] as num?)?.toInt(),
  seasons: (json['seasons'] as num?)?.toInt(),
  genres:
      (json['genres'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  tagline: json['tagline'] as String? ?? '',
  overview: json['overview'] as String? ?? '',
  poster: json['poster'] as String? ?? '',
  backdrop: json['backdrop'] as String? ?? '',
  cast:
      (json['cast'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  creator: json['creator'] as String? ?? '',
  maturity: json['maturity'] as String? ?? 'Not Rated',
  isPopular: json['isPopular'] as bool? ?? false,
  isRecommended: json['isRecommended'] as bool? ?? false,
);

Map<String, dynamic> _$TitleModelToJson(_TitleModel instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'title': instance.title,
      'type': instance.type,
      'year': instance.year,
      'releaseDate': instance.releaseDate,
      'rating': instance.rating,
      'voteCount': instance.voteCount,
      'runtime': instance.runtime,
      'seasons': instance.seasons,
      'genres': instance.genres,
      'tagline': instance.tagline,
      'overview': instance.overview,
      'poster': instance.poster,
      'backdrop': instance.backdrop,
      'cast': instance.cast,
      'creator': instance.creator,
      'maturity': instance.maturity,
      'isPopular': instance.isPopular,
      'isRecommended': instance.isRecommended,
    };
