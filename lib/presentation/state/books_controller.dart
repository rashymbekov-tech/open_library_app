import 'package:flutter/foundation.dart';

import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';

class BooksController extends ChangeNotifier {
  BooksController({required this._repository});

  final BookRepository _repository;

  List<Book> _books = const [];
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  List<Book> get books => _books;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Book> get filteredBooks {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return _books;
    }
    return _books.where((book) {
      return book.title.toLowerCase().contains(q);
    }).toList();
  }

  Future<String?> loadBooks({String query = 'flutter'}) async {
    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _books = await _repository.getBooks(query: query, limit: 30);
      return null;
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      _errorMessage = message;
      return message;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  void updateSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    _safeNotify();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    _safeNotify();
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
