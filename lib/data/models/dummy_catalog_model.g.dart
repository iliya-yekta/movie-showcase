// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dummy_catalog_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DummyCatalogModel _$DummyCatalogModelFromJson(Map<String, dynamic> json) =>
    _DummyCatalogModel(
      titles:
          (json['titles'] as List<dynamic>?)
              ?.map((e) => TitleModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TitleModel>[],
      accounts:
          (json['accounts'] as List<dynamic>?)
              ?.map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AccountModel>[],
    );

Map<String, dynamic> _$DummyCatalogModelToJson(_DummyCatalogModel instance) =>
    <String, dynamic>{'titles': instance.titles, 'accounts': instance.accounts};
