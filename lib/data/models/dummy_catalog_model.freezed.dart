// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dummy_catalog_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DummyCatalogModel {

 List<TitleModel> get titles; List<AccountModel> get accounts;
/// Create a copy of DummyCatalogModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DummyCatalogModelCopyWith<DummyCatalogModel> get copyWith => _$DummyCatalogModelCopyWithImpl<DummyCatalogModel>(this as DummyCatalogModel, _$identity);

  /// Serializes this DummyCatalogModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DummyCatalogModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DummyCatalogModel&&const DeepCollectionEquality().equals(other.titles, _this.titles)&&const DeepCollectionEquality().equals(other.accounts, _this.accounts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DummyCatalogModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.titles),const DeepCollectionEquality().hash(_this.accounts));
}

@override
String toString() {
  final _this = this as DummyCatalogModel;
  return 'DummyCatalogModel(titles: ${_this.titles}, accounts: ${_this.accounts})';
}


}

/// @nodoc
abstract mixin class $DummyCatalogModelCopyWith<$Res>  {
  factory $DummyCatalogModelCopyWith(DummyCatalogModel value, $Res Function(DummyCatalogModel) _then) = _$DummyCatalogModelCopyWithImpl;
@useResult
$Res call({
 List<TitleModel> titles, List<AccountModel> accounts
});




}
/// @nodoc
class _$DummyCatalogModelCopyWithImpl<$Res>
    implements $DummyCatalogModelCopyWith<$Res> {
  _$DummyCatalogModelCopyWithImpl(this._self, this._then);

  final DummyCatalogModel _self;
  final $Res Function(DummyCatalogModel) _then;

/// Create a copy of DummyCatalogModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? titles = null,Object? accounts = null,}) {
  return _then(DummyCatalogModel(
titles: null == titles ? _self.titles : titles // ignore: cast_nullable_to_non_nullable
as List<TitleModel>,accounts: null == accounts ? _self.accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<AccountModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [DummyCatalogModel].
extension DummyCatalogModelPatterns on DummyCatalogModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DummyCatalogModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DummyCatalogModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DummyCatalogModel value)  $default,){
final _that = this;
switch (_that) {
case _DummyCatalogModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DummyCatalogModel value)?  $default,){
final _that = this;
switch (_that) {
case _DummyCatalogModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TitleModel> titles,  List<AccountModel> accounts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DummyCatalogModel() when $default != null:
return $default(_that.titles,_that.accounts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TitleModel> titles,  List<AccountModel> accounts)  $default,) {final _that = this;
switch (_that) {
case _DummyCatalogModel():
return $default(_that.titles,_that.accounts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TitleModel> titles,  List<AccountModel> accounts)?  $default,) {final _that = this;
switch (_that) {
case _DummyCatalogModel() when $default != null:
return $default(_that.titles,_that.accounts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DummyCatalogModel implements DummyCatalogModel {
  const _DummyCatalogModel({ List<TitleModel> titles = const <TitleModel>[],  List<AccountModel> accounts = const <AccountModel>[]}): _titles = titles,_accounts = accounts;
  factory _DummyCatalogModel.fromJson(Map<String, dynamic> json) => _$DummyCatalogModelFromJson(json);

 final  List<TitleModel> _titles;
@override@JsonKey() List<TitleModel> get titles {
  if (_titles is EqualUnmodifiableListView) return _titles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_titles);
}

 final  List<AccountModel> _accounts;
@override@JsonKey() List<AccountModel> get accounts {
  if (_accounts is EqualUnmodifiableListView) return _accounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accounts);
}


/// Create a copy of DummyCatalogModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DummyCatalogModelCopyWith<_DummyCatalogModel> get copyWith => __$DummyCatalogModelCopyWithImpl<_DummyCatalogModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DummyCatalogModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DummyCatalogModel&&const DeepCollectionEquality().equals(other.titles, _titles)&&const DeepCollectionEquality().equals(other.accounts, _accounts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_titles),const DeepCollectionEquality().hash(_accounts));
}

@override
String toString() {
    return 'DummyCatalogModel(titles: $titles, accounts: $accounts)';
}


}

/// @nodoc
abstract mixin class _$DummyCatalogModelCopyWith<$Res> implements $DummyCatalogModelCopyWith<$Res> {
  factory _$DummyCatalogModelCopyWith(_DummyCatalogModel value, $Res Function(_DummyCatalogModel) _then) = __$DummyCatalogModelCopyWithImpl;
@override @useResult
$Res call({
 List<TitleModel> titles, List<AccountModel> accounts
});




}
/// @nodoc
class __$DummyCatalogModelCopyWithImpl<$Res>
    implements _$DummyCatalogModelCopyWith<$Res> {
  __$DummyCatalogModelCopyWithImpl(this._self, this._then);

  final _DummyCatalogModel _self;
  final $Res Function(_DummyCatalogModel) _then;

/// Create a copy of DummyCatalogModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? titles = null,Object? accounts = null,}) {
  return _then(_DummyCatalogModel(
titles: null == titles ? _self._titles : titles // ignore: cast_nullable_to_non_nullable
as List<TitleModel>,accounts: null == accounts ? _self._accounts : accounts // ignore: cast_nullable_to_non_nullable
as List<AccountModel>,
  ));
}


}

// dart format on
