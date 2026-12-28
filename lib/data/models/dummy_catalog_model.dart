import 'package:freezed_annotation/freezed_annotation.dart';
import 'title_model.dart';
import 'account_model.dart';

part 'dummy_catalog_model.freezed.dart';
part 'dummy_catalog_model.g.dart';

@freezed
abstract class DummyCatalogModel with _$DummyCatalogModel {
  const factory DummyCatalogModel({
    @Default(<TitleModel>[]) List<TitleModel> titles,
    @Default(<AccountModel>[]) List<AccountModel> accounts,
  }) = _DummyCatalogModel;

  factory DummyCatalogModel.fromJson(Map<String, dynamic> json) => _$DummyCatalogModelFromJson(json);
}
