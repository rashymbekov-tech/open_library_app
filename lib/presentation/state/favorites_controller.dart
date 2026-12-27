import 'package:flutter/foundation.dart';

import '../../domain/entities/book.dart';
import '../../domain/repositories/favorites_repository.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController({required this._repository});

  final FavoritesRepository _repository;

  List<Book> _favorites = [];
  bool _isLoaded = false;
  bool _disposed = false;

  List<Book> get favorites => List.unmodifiable(_favorites);
  bool get isLoaded => _isLoaded;
  int get count => _favorites.length;

  bool isFavorite(String bookId) {
    return _favorites.any((book) => book.id == bookId);
  }

  Future<void> loadFavorites() async {
    try {
      final loaded = await _repository.loadFavorites();
      _favorites = List<Book>.from(loaded);
    } catch (_) {
      _favorites = [];
    } finally {
      _isLoaded = true;
      _safeNotify();
    }
  }

  Future<void> toggleFavorite(Book book) async {
    final index = _favorites.indexWhere((item) => item.id == book.id);
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.insert(0, book);
    }
    _safeNotify();
    try {
      await _repository.saveFavorites(_favorites);
    } catch (_) {
      // Keep UI responsive even if local storage temporarily fails.
    }
  }

  Future<void> removeFavorite(String bookId) async {
    _favorites.removeWhere((item) => item.id == bookId);
    _safeNotify();
    try {
      await _repository.saveFavorites(_favorites);
    } catch (_) {
      // Keep UI responsive even if local storage temporarily fails.
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
