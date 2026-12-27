import '../entities/book.dart';
import '../entities/book_detail.dart';

abstract interface class BookRepository {
  Future<List<Book>> getBooks({String query = 'flutter', int limit = 30});
  Future<BookDetail> getBookDetail(Book book);
}
