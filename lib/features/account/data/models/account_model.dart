/// Layer: Data (Model / DTO)
/// Purpose: Freezed + `json_serializable` model for an [Account] stored in the
/// bundled seed JSON (and later mockapi.io or SQLite).
///
/// Extends the Domain entity so `AccountModel` can be passed anywhere an
/// `Account` is expected without a manual mapper. The `._` constructor forwards
/// field values to `Account`'s constructor (see `title_model.dart`).
///
/// Rebuild after editing fields: `dart run build_runner build`
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:movie_showcase/features/account/domain/entities/account.dart';

part 'account_model.freezed.dart';
part 'account_model.g.dart';

@freezed
abstract class AccountModel extends Account with _$AccountModel {
  const AccountModel._({
    required super.id,
    required super.name,
    required super.email,
    required super.password,
    super.favoriteIds = const <String>[],
    super.watchlistIds = const <String>[],
  });

  const factory AccountModel({
    required String id,
    required String name,
    required String email,
    required String password,
    @Default(<String>[]) List<String> favoriteIds,
    @Default(<String>[]) List<String> watchlistIds,
  }) = _AccountModel;

  factory AccountModel.fromJson(Map<String, dynamic> json) =>
      _$AccountModelFromJson(json);
}
