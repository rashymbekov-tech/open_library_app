import '../entities/book.dart';

abstract interface class FavoritesRepository {
  Future<List<Book>> loadFavorites();
  Future<void> saveFavorites(List<Book> favorites);
}
