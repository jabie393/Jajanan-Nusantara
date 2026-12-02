import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/snack_model.dart';

/// Offline-first repository for reading bundled snack data and persisting
/// favorite snack IDs locally via SharedPreferences.
class SnackRepository {
  SnackRepository({
    AssetBundle? assetBundle,
    this.dataAssetPath = _defaultDataAssetPath,
  }) : _assetBundle = assetBundle ?? rootBundle;

  static const String _defaultDataAssetPath = 'assets/data/snacks.json';
  static const String _favoriteIdsKey = 'favorite_snack_ids';

  final AssetBundle _assetBundle;
  final String dataAssetPath;

  /// Loads the full snack catalog from the local JSON bundle.
  Future<List<SnackItem>> loadSnacks() async {
    final String rawJson = await _assetBundle.loadString(dataAssetPath);
    final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(SnackItem.fromJson)
        .toList(growable: false);
  }

  /// Reads persisted favorite snack IDs from SharedPreferences.
  Future<Set<String>> loadFavoriteIds() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> storedIds =
        prefs.getStringList(_favoriteIdsKey) ?? const <String>[];
    return storedIds.toSet();
  }

  /// Saves favorite snack IDs to SharedPreferences.
  Future<void> saveFavoriteIds(Set<String> favoriteIds) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoriteIdsKey, favoriteIds.toList());
  }
}
