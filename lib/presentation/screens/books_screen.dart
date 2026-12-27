import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../state/books_controller.dart';
import '../state/favorites_controller.dart';
import '../widgets/book_card.dart';
import '../widgets/state_views.dart';
import 'book_detail_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({
    super.key,
    required this.bookRepository,
    required this.booksController,
    required this.favoritesController,
  });

  final BookRepository bookRepository;
  final BooksController booksController;
  final FavoritesController favoritesController;

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailScreen(
          book: book,
          bookRepository: widget.bookRepository,
          favoritesController: widget.favoritesController,
          heroPrefix: 'catalog',
        ),
      ),
    );
  }

  Future<void> _onRefresh() async {
    final error = await widget.booksController.loadBooks();
    if (!mounted || error == null) return;
    if (widget.booksController.books.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Не удалось обновить: $error'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Библиотека'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: ListenableBuilder(
              listenable: widget.booksController,
              builder: (context, _) {
                final hasQuery = widget.booksController.searchQuery.isNotEmpty;
                return TextField(
                  controller: _searchController,
                  onChanged: widget.booksController.updateSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Поиск по названию книги...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: hasQuery
                        ? IconButton(
                            tooltip: 'Очистить поиск',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              widget.booksController.clearSearch();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: colors.surfaceContainerHighest.withValues(
                      alpha: 0.65,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                widget.booksController,
                widget.favoritesController,
              ]),
              builder: (context, _) {
                final controller = widget.booksController;

                if (controller.isLoading && controller.books.isEmpty) {
                  return const LoadingView();
                }

                if (controller.errorMessage != null &&
                    controller.books.isEmpty) {
                  return ErrorView(
                    message: controller.errorMessage!,
                    onRetry: controller.loadBooks,
                  );
                }

                final books = controller.filteredBooks;
                if (books.isEmpty) {
                  final hasQuery = controller.searchQuery.trim().isNotEmpty;
                  return EmptyView(
                    icon: hasQuery
                        ? Icons.search_off_rounded
                        : Icons.library_books_outlined,
                    title: hasQuery
                        ? 'Ничего не найдено'
                        : 'Список книг пуст',
                    subtitle: hasQuery
                        ? 'Попробуйте изменить поисковый запрос.'
                        : 'Потяните экран вниз, чтобы обновить каталог.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: books.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final book = books[index];
                      final isFav =
                          widget.favoritesController.isFavorite(book.id);

                      return BookCard(
                        book: book,
                        isFavorite: isFav,
                        heroPrefix: 'catalog',
                        onTap: () => _openDetail(book),
                        onToggleFavorite: () =>
                            widget.favoritesController.toggleFavorite(book),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
