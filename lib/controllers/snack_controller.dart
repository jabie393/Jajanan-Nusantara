import 'package:flutter/foundation.dart';

import '../models/snack_model.dart';
import '../repositories/snack_repository.dart';

/// Lightweight ChangeNotifier controller managing the snack catalog,
/// search filtering, and favorite toggles without heavy external packages.
class SnackController extends ChangeNotifier {
  SnackController({SnackRepository? repository})
      : _repository = repository ?? SnackRepository();

  final SnackRepository _repository;

  List<SnackItem> _snacks = const <SnackItem>[];
  Set<String> _favoriteIds = <String>{};
  String _homeSearchQuery = '';
  String _favoriteSearchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  List<SnackItem> get allSnacks => _snacks;
  Set<String> get favoriteIds => Set<String>.unmodifiable(_favoriteIds);
  String get homeSearchQuery => _homeSearchQuery;
  String get favoriteSearchQuery => _favoriteSearchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Returns snacks filtered by the Home tab search query.
  List<SnackItem> get filteredHomeSnacks =>
      _filterSnacks(_snacks, _homeSearchQuery);

  /// Returns favorited snacks filtered by the Favorites tab search query.
  List<SnackItem> get filteredFavoriteSnacks {
    final List<SnackItem> favorites = _snacks
        .where((snack) => _favoriteIds.contains(snack.id))
        .toList(growable: false);
    return _filterSnacks(favorites, _favoriteSearchQuery);
  }

  /// Loads offline snack entries and saved favorites.
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        _repository.loadSnacks(),
        _repository.loadFavoriteIds(),
      ]);
      _snacks = results[0] as List<SnackItem>;
      _favoriteIds = results[1] as Set<String>;
    } catch (_) {
      _errorMessage = 'Gagal memuat data jajanan. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(String snackId) => _favoriteIds.contains(snackId);

  /// Toggles favorite status with immediate UI update and local persistence.
  Future<void> toggleFavorite(String snackId) async {
    final Set<String> updated = Set<String>.from(_favoriteIds);
    if (updated.contains(snackId)) {
      updated.remove(snackId);
    } else {
      updated.add(snackId);
    }
    _favoriteIds = updated;
    notifyListeners();

    try {
      await _repository.saveFavoriteIds(_favoriteIds);
    } catch (_) {
      // Keep UI state intact even if disk write fails temporarily.
    }
  }

  void setHomeSearchQuery(String query) {
    if (_homeSearchQuery == query) return;
    _homeSearchQuery = query;
    notifyListeners();
  }

  void setFavoriteSearchQuery(String query) {
    if (_favoriteSearchQuery == query) return;
    _favoriteSearchQuery = query;
    notifyListeners();
  }

  List<SnackItem> _filterSnacks(List<SnackItem> source, String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return source;
    }
    return source.where((snack) {
      return snack.name.toLowerCase().contains(normalized) ||
          snack.origin.toLowerCase().contains(normalized) ||
          snack.category.toLowerCase().contains(normalized) ||
          snack.taste.toLowerCase().contains(normalized);
    }).toList(growable: false);
  }
}
