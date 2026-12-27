import '../../domain/entities/book.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_datasource.dart';
import '../models/book_model.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl({required this._localDataSource});

  final FavoritesLocalDataSource _localDataSource;

  @override
  Future<List<Book>> loadFavorites() {
    return _localDataSource.loadFavorites();
  }

  @override
  Future<void> saveFavorites(List<Book> favorites) {
    final models = favorites.map(BookModel.fromEntity).toList();
    return _localDataSource.saveFavorites(models);
  }
}
