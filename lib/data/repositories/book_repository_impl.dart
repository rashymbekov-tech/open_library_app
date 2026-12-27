import '../../domain/entities/book.dart';
import '../../domain/entities/book_detail.dart';
import '../../domain/repositories/book_repository.dart';
import '../datasources/book_remote_datasource.dart';

class BookRepositoryImpl implements BookRepository {
  BookRepositoryImpl({required this._remoteDataSource});

  final BookRemoteDataSource _remoteDataSource;

  @override
  Future<List<Book>> getBooks({String query = 'flutter', int limit = 30}) {
    return _remoteDataSource.fetchBooks(query: query, limit: limit);
  }

  @override
  Future<BookDetail> getBookDetail(Book book) {
    return _remoteDataSource.fetchBookDetail(book);
  }
}
