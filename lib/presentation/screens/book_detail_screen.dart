import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book.dart';
import '../../domain/entities/book_detail.dart';
import '../../domain/repositories/book_repository.dart';
import '../state/favorites_controller.dart';
import '../widgets/book_cover.dart';
import '../widgets/state_views.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({
    super.key,
    required this.book,
    required this.bookRepository,
    required this.favoritesController,
    this.heroPrefix = 'book',
  });

  final Book book;
  final BookRepository bookRepository;
  final FavoritesController favoritesController;
  final String heroPrefix;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  BookDetail? _detail;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await widget.bookRepository.getBookDetail(widget.book);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('О книге'),
        actions: [
          ListenableBuilder(
            listenable: widget.favoritesController,
            builder: (context, _) {
              final isFav =
                  widget.favoritesController.isFavorite(widget.book.id);
              return IconButton(
                onPressed: () =>
                    widget.favoritesController.toggleFavorite(widget.book),
                tooltip: isFav
                    ? 'Удалить из избранного'
                    : 'Добавить в избранное',
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? colors.error : colors.onSurface,
                ),
              );
            },
          ),
        ],
      ),
      body: _buildBody(theme, colors),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colors) {
    if (_isLoading) {
      return const LoadingView(message: 'Загрузка описания...');
    }

    if (_errorMessage != null && _detail == null) {
      return ErrorView(
        message: _errorMessage!,
        onRetry: _loadDetail,
      );
    }

    final detail = _detail!;
    final yearText = detail.firstPublishYear ?? 'Не указан';
    final descriptionText = detail.description ??
        'Описание для этой книги отсутствует в Open Library.';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: BookCover(
              coverUrl: detail.coverUrl,
              title: detail.title,
              width: 176,
              height: 256,
              borderRadius: 18,
              heroTag: '${widget.heroPrefix}-${widget.book.id}',
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              detail.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              detail.author,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _InfoTile(
                  icon: Icons.calendar_today_rounded,
                  label: 'Год издания',
                  value: yearText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoTile(
                  icon: Icons.person_outline_rounded,
                  label: 'Автор',
                  value: detail.author,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ListenableBuilder(
            listenable: widget.favoritesController,
            builder: (context, _) {
              final isFav =
                  widget.favoritesController.isFavorite(widget.book.id);
              return SizedBox(
                width: double.infinity,
                child: isFav
                    ? OutlinedButton.icon(
                        onPressed: () => widget.favoritesController
                            .toggleFavorite(widget.book),
                        icon: Icon(
                          Icons.favorite_rounded,
                          color: colors.error,
                        ),
                        label: const Text('В избранном — удалить'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      )
                    : FilledButton.icon(
                        onPressed: () => widget.favoritesController
                            .toggleFavorite(widget.book),
                        icon: const Icon(Icons.favorite_border_rounded),
                        label: const Text('Добавить в избранное'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Описание',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Text(
              descriptionText,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
                color: colors.onSurface,
              ),
            ),
          ),
          if (detail.subjects.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Темы',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: detail.subjects
                  .map(
                    (subject) => Chip(
                      label: Text(subject),
                      backgroundColor: colors.secondaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
