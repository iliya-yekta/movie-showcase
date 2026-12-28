// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'title_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TitleModel {

 String get uid; String get title; String get type; int get year;@JsonKey(name: 'releaseDate') String get releaseDate; double get rating;@JsonKey(name: 'voteCount') int get voteCount; int? get runtime; int? get seasons; List<String> get genres; String get tagline; String get overview; String get poster; String get backdrop; List<String> get cast; String get creator; String get maturity; bool get isPopular; bool get isRecommended;
/// Create a copy of TitleModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleModelCopyWith<TitleModel> get copyWith => _$TitleModelCopyWithImpl<TitleModel>(this as TitleModel, _$identity);

  /// Serializes this TitleModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TitleModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleModel&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.releaseDate, _this.releaseDate) || other.releaseDate == _this.releaseDate)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.voteCount, _this.voteCount) || other.voteCount == _this.voteCount)&&(identical(other.runtime, _this.runtime) || other.runtime == _this.runtime)&&(identical(other.seasons, _this.seasons) || other.seasons == _this.seasons)&&const DeepCollectionEquality().equals(other.genres, _this.genres)&&(identical(other.tagline, _this.tagline) || other.tagline == _this.tagline)&&(identical(other.overview, _this.overview) || other.overview == _this.overview)&&(identical(other.poster, _this.poster) || other.poster == _this.poster)&&(identical(other.backdrop, _this.backdrop) || other.backdrop == _this.backdrop)&&const DeepCollectionEquality().equals(other.cast, _this.cast)&&(identical(other.creator, _this.creator) || other.creator == _this.creator)&&(identical(other.maturity, _this.maturity) || other.maturity == _this.maturity)&&(identical(other.isPopular, _this.isPopular) || other.isPopular == _this.isPopular)&&(identical(other.isRecommended, _this.isRecommended) || other.isRecommended == _this.isRecommended));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TitleModel;
  return Object.hashAll([runtimeType,_this.uid,_this.title,_this.type,_this.year,_this.releaseDate,_this.rating,_this.voteCount,_this.runtime,_this.seasons,const DeepCollectionEquality().hash(_this.genres),_this.tagline,_this.overview,_this.poster,_this.backdrop,const DeepCollectionEquality().hash(_this.cast),_this.creator,_this.maturity,_this.isPopular,_this.isRecommended]);
}

@override
String toString() {
  final _this = this as TitleModel;
  return 'TitleModel(uid: ${_this.uid}, title: ${_this.title}, type: ${_this.type}, year: ${_this.year}, releaseDate: ${_this.releaseDate}, rating: ${_this.rating}, voteCount: ${_this.voteCount}, runtime: ${_this.runtime}, seasons: ${_this.seasons}, genres: ${_this.genres}, tagline: ${_this.tagline}, overview: ${_this.overview}, poster: ${_this.poster}, backdrop: ${_this.backdrop}, cast: ${_this.cast}, creator: ${_this.creator}, maturity: ${_this.maturity}, isPopular: ${_this.isPopular}, isRecommended: ${_this.isRecommended})';
}


}

/// @nodoc
abstract mixin class $TitleModelCopyWith<$Res>  {
  factory $TitleModelCopyWith(TitleModel value, $Res Function(TitleModel) _then) = _$TitleModelCopyWithImpl;
@useResult
$Res call({
 String uid, String title, String type, int year,@JsonKey(name: 'releaseDate') String releaseDate, double rating,@JsonKey(name: 'voteCount') int voteCount, int? runtime, int? seasons, List<String> genres, String tagline, String overview, String poster, String backdrop, List<String> cast, String creator, String maturity, bool isPopular, bool isRecommended
});




}
/// @nodoc
class _$TitleModelCopyWithImpl<$Res>
    implements $TitleModelCopyWith<$Res> {
  _$TitleModelCopyWithImpl(this._self, this._then);

  final TitleModel _self;
  final $Res Function(TitleModel) _then;

/// Create a copy of TitleModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? title = null,Object? type = null,Object? year = null,Object? releaseDate = null,Object? rating = null,Object? voteCount = null,Object? runtime = freezed,Object? seasons = freezed,Object? genres = null,Object? tagline = null,Object? overview = null,Object? poster = null,Object? backdrop = null,Object? cast = null,Object? creator = null,Object? maturity = null,Object? isPopular = null,Object? isRecommended = null,}) {
  return _then(TitleModel(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,releaseDate: null == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,voteCount: null == voteCount ? _self.voteCount : voteCount // ignore: cast_nullable_to_non_nullable
as int,runtime: freezed == runtime ? _self.runtime : runtime // ignore: cast_nullable_to_non_nullable
as int?,seasons: freezed == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as int?,genres: null == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,tagline: null == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String,overview: null == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String,poster: null == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as String,backdrop: null == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as String,cast: null == cast ? _self.cast : cast // ignore: cast_nullable_to_non_nullable
as List<String>,creator: null == creator ? _self.creator : creator // ignore: cast_nullable_to_non_nullable
as String,maturity: null == maturity ? _self.maturity : maturity // ignore: cast_nullable_to_non_nullable
as String,isPopular: null == isPopular ? _self.isPopular : isPopular // ignore: cast_nullable_to_non_nullable
as bool,isRecommended: null == isRecommended ? _self.isRecommended : isRecommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TitleModel].
extension TitleModelPatterns on TitleModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TitleModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TitleModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TitleModel value)  $default,){
final _that = this;
switch (_that) {
case _TitleModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TitleModel value)?  $default,){
final _that = this;
switch (_that) {
case _TitleModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String title,  String type,  int year, @JsonKey(name: 'releaseDate')  String releaseDate,  double rating, @JsonKey(name: 'voteCount')  int voteCount,  int? runtime,  int? seasons,  List<String> genres,  String tagline,  String overview,  String poster,  String backdrop,  List<String> cast,  String creator,  String maturity,  bool isPopular,  bool isRecommended)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TitleModel() when $default != null:
return $default(_that.uid,_that.title,_that.type,_that.year,_that.releaseDate,_that.rating,_that.voteCount,_that.runtime,_that.seasons,_that.genres,_that.tagline,_that.overview,_that.poster,_that.backdrop,_that.cast,_that.creator,_that.maturity,_that.isPopular,_that.isRecommended);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String title,  String type,  int year, @JsonKey(name: 'releaseDate')  String releaseDate,  double rating, @JsonKey(name: 'voteCount')  int voteCount,  int? runtime,  int? seasons,  List<String> genres,  String tagline,  String overview,  String poster,  String backdrop,  List<String> cast,  String creator,  String maturity,  bool isPopular,  bool isRecommended)  $default,) {final _that = this;
switch (_that) {
case _TitleModel():
return $default(_that.uid,_that.title,_that.type,_that.year,_that.releaseDate,_that.rating,_that.voteCount,_that.runtime,_that.seasons,_that.genres,_that.tagline,_that.overview,_that.poster,_that.backdrop,_that.cast,_that.creator,_that.maturity,_that.isPopular,_that.isRecommended);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String title,  String type,  int year, @JsonKey(name: 'releaseDate')  String releaseDate,  double rating, @JsonKey(name: 'voteCount')  int voteCount,  int? runtime,  int? seasons,  List<String> genres,  String tagline,  String overview,  String poster,  String backdrop,  List<String> cast,  String creator,  String maturity,  bool isPopular,  bool isRecommended)?  $default,) {final _that = this;
switch (_that) {
case _TitleModel() when $default != null:
return $default(_that.uid,_that.title,_that.type,_that.year,_that.releaseDate,_that.rating,_that.voteCount,_that.runtime,_that.seasons,_that.genres,_that.tagline,_that.overview,_that.poster,_that.backdrop,_that.cast,_that.creator,_that.maturity,_that.isPopular,_that.isRecommended);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TitleModel extends TitleModel {
  const _TitleModel({required this.uid, required this.title, required this.type, required this.year, @JsonKey(name: 'releaseDate') required this.releaseDate, required this.rating, @JsonKey(name: 'voteCount') required this.voteCount, this.runtime, this.seasons,  List<String> genres = const <String>[], this.tagline = '', this.overview = '', this.poster = '', this.backdrop = '',  List<String> cast = const <String>[], this.creator = '', this.maturity = 'Not Rated', this.isPopular = false, this.isRecommended = false}): _genres = genres,_cast = cast,super._();
  factory _TitleModel.fromJson(Map<String, dynamic> json) => _$TitleModelFromJson(json);

@override final  String uid;
@override final  String title;
@override final  String type;
@override final  int year;
@override@JsonKey(name: 'releaseDate') final  String releaseDate;
@override final  double rating;
@override@JsonKey(name: 'voteCount') final  int voteCount;
@override final  int? runtime;
@override final  int? seasons;
 final  List<String> _genres;
@override@JsonKey() List<String> get genres {
  if (_genres is EqualUnmodifiableListView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genres);
}

@override@JsonKey() final  String tagline;
@override@JsonKey() final  String overview;
@override@JsonKey() final  String poster;
@override@JsonKey() final  String backdrop;
 final  List<String> _cast;
@override@JsonKey() List<String> get cast {
  if (_cast is EqualUnmodifiableListView) return _cast;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cast);
}

@override@JsonKey() final  String creator;
@override@JsonKey() final  String maturity;
@override@JsonKey() final  bool isPopular;
@override@JsonKey() final  bool isRecommended;

/// Create a copy of TitleModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleModelCopyWith<_TitleModel> get copyWith => __$TitleModelCopyWithImpl<_TitleModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TitleModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleModel&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.year, year) || other.year == year)&&(identical(other.releaseDate, releaseDate) || other.releaseDate == releaseDate)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.voteCount, voteCount) || other.voteCount == voteCount)&&(identical(other.runtime, runtime) || other.runtime == runtime)&&(identical(other.seasons, seasons) || other.seasons == seasons)&&const DeepCollectionEquality().equals(other.genres, _genres)&&(identical(other.tagline, tagline) || other.tagline == tagline)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.poster, poster) || other.poster == poster)&&(identical(other.backdrop, backdrop) || other.backdrop == backdrop)&&const DeepCollectionEquality().equals(other.cast, _cast)&&(identical(other.creator, creator) || other.creator == creator)&&(identical(other.maturity, maturity) || other.maturity == maturity)&&(identical(other.isPopular, isPopular) || other.isPopular == isPopular)&&(identical(other.isRecommended, isRecommended) || other.isRecommended == isRecommended));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,uid,title,type,year,releaseDate,rating,voteCount,runtime,seasons,const DeepCollectionEquality().hash(_genres),tagline,overview,poster,backdrop,const DeepCollectionEquality().hash(_cast),creator,maturity,isPopular,isRecommended]);
}

@override
String toString() {
    return 'TitleModel(uid: $uid, title: $title, type: $type, year: $year, releaseDate: $releaseDate, rating: $rating, voteCount: $voteCount, runtime: $runtime, seasons: $seasons, genres: $genres, tagline: $tagline, overview: $overview, poster: $poster, backdrop: $backdrop, cast: $cast, creator: $creator, maturity: $maturity, isPopular: $isPopular, isRecommended: $isRecommended)';
}


}

/// @nodoc
abstract mixin class _$TitleModelCopyWith<$Res> implements $TitleModelCopyWith<$Res> {
  factory _$TitleModelCopyWith(_TitleModel value, $Res Function(_TitleModel) _then) = __$TitleModelCopyWithImpl;
@override @useResult
$Res call({
 String uid, String title, String type, int year,@JsonKey(name: 'releaseDate') String releaseDate, double rating,@JsonKey(name: 'voteCount') int voteCount, int? runtime, int? seasons, List<String> genres, String tagline, String overview, String poster, String backdrop, List<String> cast, String creator, String maturity, bool isPopular, bool isRecommended
});




}
/// @nodoc
class __$TitleModelCopyWithImpl<$Res>
    implements _$TitleModelCopyWith<$Res> {
  __$TitleModelCopyWithImpl(this._self, this._then);

  final _TitleModel _self;
  final $Res Function(_TitleModel) _then;

/// Create a copy of TitleModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? title = null,Object? type = null,Object? year = null,Object? releaseDate = null,Object? rating = null,Object? voteCount = null,Object? runtime = freezed,Object? seasons = freezed,Object? genres = null,Object? tagline = null,Object? overview = null,Object? poster = null,Object? backdrop = null,Object? cast = null,Object? creator = null,Object? maturity = null,Object? isPopular = null,Object? isRecommended = null,}) {
  return _then(_TitleModel(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,releaseDate: null == releaseDate ? _self.releaseDate : releaseDate // ignore: cast_nullable_to_non_nullable
as String,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,voteCount: null == voteCount ? _self.voteCount : voteCount // ignore: cast_nullable_to_non_nullable
as int,runtime: freezed == runtime ? _self.runtime : runtime // ignore: cast_nullable_to_non_nullable
as int?,seasons: freezed == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as int?,genres: null == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,tagline: null == tagline ? _self.tagline : tagline // ignore: cast_nullable_to_non_nullable
as String,overview: null == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String,poster: null == poster ? _self.poster : poster // ignore: cast_nullable_to_non_nullable
as String,backdrop: null == backdrop ? _self.backdrop : backdrop // ignore: cast_nullable_to_non_nullable
as String,cast: null == cast ? _self._cast : cast // ignore: cast_nullable_to_non_nullable
as List<String>,creator: null == creator ? _self.creator : creator // ignore: cast_nullable_to_non_nullable
as String,maturity: null == maturity ? _self.maturity : maturity // ignore: cast_nullable_to_non_nullable
as String,isPopular: null == isPopular ? _self.isPopular : isPopular // ignore: cast_nullable_to_non_nullable
as bool,isRecommended: null == isRecommended ? _self.isRecommended : isRecommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
