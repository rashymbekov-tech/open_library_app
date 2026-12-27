import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_library_app/data/models/book_detail_model.dart';
import 'package:open_library_app/data/models/book_model.dart';
import 'package:open_library_app/domain/entities/book.dart';
import 'package:open_library_app/domain/entities/book_detail.dart';
import 'package:open_library_app/domain/repositories/book_repository.dart';
import 'package:open_library_app/domain/repositories/favorites_repository.dart';
import 'package:open_library_app/main.dart';

class _FakeBookRepository implements BookRepository {
  _FakeBookRepository({
    this.shouldFail = false,
    this.shouldFailDetail = false,
  });

  bool shouldFail;
  bool shouldFailDetail;

  static const sampleBooks = [
    Book(
      id: 'OL1W',
      title: 'Flutter in Action',
      author: 'Eric Windmill',
      firstPublishYear: 2019,
    ),
    Book(
      id: 'OL2W',
      title: 'Dart Apprentice',
      author: 'Jonathan Sande',
      firstPublishYear: 2021,
    ),
  ];

  @override
  Future<List<Book>> getBooks({String query = 'flutter', int limit = 30}) async {
    if (shouldFail) {
      throw Exception('Нет подключения к интернету.');
    }
    return sampleBooks;
  }

  @override
  Future<BookDetail> getBookDetail(Book book) async {
    if (shouldFailDetail) {
      throw Exception('Ошибка загрузки описания книги.');
    }
    return BookDetail(
      id: book.id,
      title: book.title,
      author: book.author,
      firstPublishYear: book.firstPublishYear?.toString(),
      description: 'Подробное описание книги ${book.title}.',
      subjects: const ['Flutter', 'Mobile Development'],
    );
  }
}

class _FakeFavoritesRepository implements FavoritesRepository {
  List<Book> stored = [];

  @override
  Future<List<Book>> loadFavorites() async => List<Book>.from(stored);

  @override
  Future<void> saveFavorites(List<Book> favorites) async {
    stored = List<Book>.from(favorites);
  }
}

void main() {
  group('Models', () {
    test('BookModel parses search JSON and round-trips local JSON', () {
      final model = BookModel.fromSearchJson({
        'key': '/works/OL12345W',
        'title': 'Beginning Flutter',
        'author_name': ['Marco Napoli'],
        'cover_i': 987654,
        'first_publish_year': 2020,
      });

      expect(model.id, 'OL12345W');
      expect(model.title, 'Beginning Flutter');
      expect(model.author, 'Marco Napoli');
      expect(
        model.coverUrl,
        'https://covers.openlibrary.org/b/id/987654-M.jpg',
      );
      expect(model.firstPublishYear, 2020);

      final restored = BookModel.fromLocalJson(model.toLocalJson());
      expect(restored.id, model.id);
      expect(restored.title, model.title);
      expect(restored.author, model.author);
      expect(restored.coverUrl, model.coverUrl);
      expect(restored.firstPublishYear, model.firstPublishYear);
    });

    test('BookDetailModel supports both string and map descriptions', () {
      const fallback = Book(
        id: 'OL1W',
        title: 'Fallback Title',
        author: 'Author Name',
        firstPublishYear: 2019,
      );

      final fromString = BookDetailModel.fromJson({
        'description': 'Simple text description',
      }, fallback);
      expect(fromString.description, 'Simple text description');
      expect(fromString.firstPublishYear, '2019');

      final fromMap = BookDetailModel.fromJson({
        'description': {'type': '/type/text', 'value': 'Typed description'},
        'first_publish_date': '2022',
      }, fallback);
      expect(fromMap.description, 'Typed description');
      expect(fromMap.firstPublishYear, '2022');
    });
  });

  group('App flows', () {
    testWidgets('loads books, filters by title, opens detail, toggles favorite',
        (tester) async {
      final bookRepo = _FakeBookRepository();
      final favRepo = _FakeFavoritesRepository();

      await tester.pumpWidget(
        OpenLibraryApp(
          bookRepository: bookRepo,
          favoritesRepository: favRepo,
        ),
      );
      await tester.pumpAndSettle();

      // Both books visible (cover placeholder + card title)
      expect(find.text('Flutter in Action'), findsWidgets);
      expect(find.text('Dart Apprentice'), findsWidgets);

      // Search filters by title
      await tester.enterText(find.byType(TextField), 'Dart');
      await tester.pumpAndSettle();
      expect(find.text('Dart Apprentice'), findsWidgets);
      expect(find.text('Flutter in Action'), findsNothing);

      // Clear search
      await tester.tap(find.byTooltip('Очистить поиск'));
      await tester.pumpAndSettle();
      expect(find.text('Flutter in Action'), findsWidgets);

      // Open details screen
      await tester.tap(find.text('Flutter in Action').first);
      await tester.pumpAndSettle();
      expect(find.text('О книге'), findsOneWidget);
      expect(
        find.text('Подробное описание книги Flutter in Action.'),
        findsOneWidget,
      );

      // Add to favorites from detail screen
      await tester.tap(find.text('Добавить в избранное'));
      await tester.pumpAndSettle();
      expect(find.text('В избранном — удалить'), findsOneWidget);
      expect(favRepo.stored.length, 1);

      // Go back and switch to Favorites tab
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Избранное'));
      await tester.pumpAndSettle();

      expect(find.text('Flutter in Action'), findsWidgets);
    });

    testWidgets('shows error state and recovers on retry', (tester) async {
      final bookRepo = _FakeBookRepository(shouldFail: true);
      final favRepo = _FakeFavoritesRepository();

      await tester.pumpWidget(
        OpenLibraryApp(
          bookRepository: bookRepo,
          favoritesRepository: favRepo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Не удалось загрузить данные'), findsOneWidget);
      expect(find.text('Повторить'), findsOneWidget);

      bookRepo.shouldFail = false;
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();

      expect(find.text('Flutter in Action'), findsWidgets);
    });

    test('BookModel handles missing fields and invalid cover_i', () {
      final model = BookModel.fromSearchJson({
        'key': '/works/OL99W',
        'cover_i': -1,
        'author_name': <dynamic>[],
        'first_publish_year': 2020.0,
      });

      expect(model.id, 'OL99W');
      expect(model.title, 'Без названия');
      expect(model.author, 'Неизвестный автор');
      expect(model.coverUrl, isNull);
      expect(model.firstPublishYear, 2020);
    });

    testWidgets('shows empty search state and handles detail error retry',
        (tester) async {
      final bookRepo = _FakeBookRepository(shouldFailDetail: true);
      final favRepo = _FakeFavoritesRepository();

      await tester.pumpWidget(
        OpenLibraryApp(
          bookRepository: bookRepo,
          favoritesRepository: favRepo,
        ),
      );
      await tester.pumpAndSettle();

      // Empty search result
      await tester.enterText(find.byType(TextField), 'NonexistentBookXYZ');
      await tester.pumpAndSettle();
      expect(find.text('Ничего не найдено'), findsOneWidget);

      await tester.tap(find.byTooltip('Очистить поиск'));
      await tester.pumpAndSettle();

      // Detail error -> retry -> success
      await tester.tap(find.text('Flutter in Action').first);
      await tester.pumpAndSettle();
      expect(find.text('Не удалось загрузить данные'), findsOneWidget);
      expect(find.text('Повторить'), findsOneWidget);

      bookRepo.shouldFailDetail = false;
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(
        find.text('Подробное описание книги Flutter in Action.'),
        findsOneWidget,
      );
    });

    testWidgets('shows empty favorites state and removes saved book',
        (tester) async {
      final bookRepo = _FakeBookRepository();
      final favRepo = _FakeFavoritesRepository();

      await tester.pumpWidget(
        OpenLibraryApp(
          bookRepository: bookRepo,
          favoritesRepository: favRepo,
        ),
      );
      await tester.pumpAndSettle();

      // Initially empty
      await tester.tap(find.text('Избранное'));
      await tester.pumpAndSettle();
      expect(find.text('В избранном пока пусто'), findsOneWidget);

      // Add from catalog
      await tester.tap(find.text('Библиотека'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Добавить в избранное').first);
      await tester.pumpAndSettle();
      expect(favRepo.stored.length, 1);

      // Remove from Favorites tab
      await tester.tap(find.text('Избранное'));
      await tester.pumpAndSettle();
      expect(find.text('Flutter in Action'), findsWidgets);
      await tester.tap(find.byTooltip('Удалить из избранного'));
      await tester.pumpAndSettle();
      expect(find.text('В избранном пока пусто'), findsOneWidget);
      expect(favRepo.stored, isEmpty);
    });
  });
}
