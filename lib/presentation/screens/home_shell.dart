import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/book_repository.dart';
import '../state/books_controller.dart';
import '../state/favorites_controller.dart';
import 'books_screen.dart';
import 'favorites_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.bookRepository,
    required this.booksController,
    required this.favoritesController,
  });

  final BookRepository bookRepository;
  final BooksController booksController;
  final FavoritesController favoritesController;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          BooksScreen(
            bookRepository: widget.bookRepository,
            booksController: widget.booksController,
            favoritesController: widget.favoritesController,
          ),
          FavoritesScreen(
            bookRepository: widget.bookRepository,
            favoritesController: widget.favoritesController,
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.favoritesController,
        builder: (context, _) {
          final count = widget.favoritesController.count;
          return NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Библиотека',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.favorite_border_rounded),
                ),
                selectedIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.favorite_rounded),
                ),
                label: 'Избранное',
              ),
            ],
          );
        },
      ),
    );
  }
}
