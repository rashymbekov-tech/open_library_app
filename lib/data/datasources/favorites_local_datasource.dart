import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/book_model.dart';

class FavoritesLocalDataSource {
  static const _storageKey = 'favorite_books_v1';

  Future<List<BookModel>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey);
    if (rawList == null || rawList.isEmpty) {
      return const [];
    }

    final result = <BookModel>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final book = BookModel.fromLocalJson(decoded);
          if (book.id.isNotEmpty) {
            result.add(book);
          }
        }
      } catch (_) {
        // Ignore corrupted entries instead of crashing on startup.
      }
    }
    return result;
  }

  Future<void> saveFavorites(List<BookModel> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        favorites.map((book) => jsonEncode(book.toLocalJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }
}
