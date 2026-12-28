import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/dummy_catalog_model.dart';

class TitleLocalDataSource {
  Future<DummyCatalogModel> loadCatalog() async {
    final raw = await rootBundle.loadString('assets/data/dummy_data.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return DummyCatalogModel.fromJson(json);
  }
}
