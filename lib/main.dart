import 'package:material_ui/material_ui.dart';

import 'data/datasources/book_remote_datasource.dart';
import 'data/datasources/favorites_local_datasource.dart';
import 'data/repositories/book_repository_impl.dart';
import 'data/repositories/favorites_repository_impl.dart';
import 'domain/repositories/book_repository.dart';
import 'domain/repositories/favorites_repository.dart';
import 'presentation/screens/home_shell.dart';
import 'presentation/state/books_controller.dart';
import 'presentation/state/favorites_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final bookRepository = BookRepositoryImpl(
    remoteDataSource: BookRemoteDataSource(),
  );
  final favoritesRepository = FavoritesRepositoryImpl(
    localDataSource: FavoritesLocalDataSource(),
  );

  runApp(
    OpenLibraryApp(
      bookRepository: bookRepository,
      favoritesRepository: favoritesRepository,
    ),
  );
}

class OpenLibraryApp extends StatefulWidget {
  const OpenLibraryApp({
    super.key,
    required this.bookRepository,
    required this.favoritesRepository,
  });

  final BookRepository bookRepository;
  final FavoritesRepository favoritesRepository;

  @override
  State<OpenLibraryApp> createState() => _OpenLibraryAppState();
}

class _OpenLibraryAppState extends State<OpenLibraryApp> {
  late final BooksController _booksController;
  late final FavoritesController _favoritesController;

  @override
  void initState() {
    super.initState();
    _booksController = BooksController(repository: widget.bookRepository)
      ..loadBooks();
    _favoritesController =
        FavoritesController(repository: widget.favoritesRepository)
          ..loadFavorites();
  }

  @override
  void dispose() {
    _booksController.dispose();
    _favoritesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2B5B6C),
      brightness: Brightness.light,
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2B5B6C),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'Библиотека Open Library',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: lightScheme.surface,
        appBarTheme: const AppBarTheme(
          scrolledUnderElevation: 0.5,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A2428),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        scaffoldBackgroundColor: darkScheme.surface,
      ),
      home: HomeShell(
        bookRepository: widget.bookRepository,
        booksController: _booksController,
        favoritesController: _favoritesController,
      ),
    );
  }
}
