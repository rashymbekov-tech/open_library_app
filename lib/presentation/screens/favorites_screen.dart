import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../state/favorites_controller.dart';
import '../widgets/book_card.dart';
import '../widgets/state_views.dart';
import 'book_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.bookRepository,
    required this.favoritesController,
  });

  final BookRepository bookRepository;
  final FavoritesController favoritesController;

  void _openDetail(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailScreen(
          book: book,
          bookRepository: bookRepository,
          favoritesController: favoritesController,
          heroPrefix: 'favorites',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Избранное'),
        centerTitle: false,
      ),
      body: ListenableBuilder(
        listenable: favoritesController,
        builder: (context, _) {
          if (!favoritesController.isLoaded) {
            return const LoadingView(message: 'Загрузка избранного...');
          }

          final favorites = favoritesController.favorites;
          if (favorites.isEmpty) {
            return const EmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'В избранном пока пусто',
              subtitle:
                  'Нажмите на сердечко рядом с понравившейся книгой, чтобы сохранить её здесь.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: favorites.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final book = favorites[index];
              return BookCard(
                book: book,
                isFavorite: true,
                heroPrefix: 'favorites',
                onTap: () => _openDetail(context, book),
                onToggleFavorite: () =>
                    favoritesController.removeFavorite(book.id),
              );
            },
          );
        },
      ),
    );
  }
}
