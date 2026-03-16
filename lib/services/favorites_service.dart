import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/establishment.dart';

class FavoritesService extends ChangeNotifier {
  static const String _favoritesKey = 'favorites';
  List<Establishment> _favorites = [];

  List<Establishment> get favorites => _favorites;

  FavoritesService() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];
    _favorites = favoritesJson
        .map((json) => Establishment.fromJson(jsonDecode(json)))
        .toList();
    notifyListeners();
  }

  Future<void> toggleFavorite(Establishment establishment) async {
    final index = _favorites.indexWhere((e) => e.id == establishment.id);
    
    if (index == -1) {
      _favorites.add(establishment);
    } else {
      _favorites.removeAt(index);
    }

    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = _favorites
        .map((e) => jsonEncode(e.toMap()))  // ✅ Utilise toMap() au lieu de toJson()
        .toList();
    await prefs.setStringList(_favoritesKey, favoritesJson);
    
    notifyListeners();
  }

  bool isFavorite(int establishmentId) {
    return _favorites.any((e) => e.id == establishmentId);
  }

  Future<void> removeFavorite(int establishmentId) async {
    _favorites.removeWhere((e) => e.id == establishmentId);
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = _favorites
        .map((e) => jsonEncode(e.toMap()))  // ✅ Utilise toMap()
        .toList();
    await prefs.setStringList(_favoritesKey, favoritesJson);
    notifyListeners();
  }
}