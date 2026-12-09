import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/constants.dart';
import '../models/client_models.dart';

class ClientRepository {
  ClientRepository({this.bundle});

  final AssetBundle? bundle;
  List<PoliticalClient>? _cache;

  Future<List<PoliticalClient>> getClients() async {
    if (_cache != null) return _cache!;
    final raw = await (bundle ?? rootBundle).loadString(
      AppConstants.clientsAssetPath,
    );
    final list = (jsonDecode(raw) as Map<String, dynamic>)['clients'] as List;
    _cache = list
        .map((e) => PoliticalClient.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _cache!;
  }
}
