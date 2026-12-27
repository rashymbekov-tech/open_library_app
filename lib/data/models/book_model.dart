import '../../domain/entities/book.dart';

class BookModel extends Book {
  const BookModel({
    required super.id,
    required super.title,
    required super.author,
    super.coverUrl,
    super.firstPublishYear,
  });

  factory BookModel.fromSearchJson(Map<String, dynamic> json) {
    final rawKey = (json['key'] as String?) ?? '';
    final id = rawKey.replaceFirst('/works/', '').trim();

    final title = ((json['title'] as String?) ?? 'Без названия').trim();

    final authorsRaw = json['author_name'];
    final author = authorsRaw is List && authorsRaw.isNotEmpty
        ? authorsRaw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).join(', ')
        : 'Неизвестный автор';

    final coverId = json['cover_i'];
    final coverUrl = coverId is int && coverId > 0
        ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
        : null;

    final yearRaw = json['first_publish_year'];
    final firstPublishYear = yearRaw is num ? yearRaw.toInt() : null;

    return BookModel(
      id: id,
      title: title,
      author: author.isEmpty ? 'Неизвестный автор' : author,
      coverUrl: coverUrl,
      firstPublishYear: firstPublishYear,
    );
  }

  factory BookModel.fromLocalJson(Map<String, dynamic> json) {
    final yearRaw = json['firstPublishYear'];
    return BookModel(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Без названия',
      author: (json['author'] as String?) ?? 'Неизвестный автор',
      coverUrl: json['coverUrl'] as String?,
      firstPublishYear: yearRaw is num ? yearRaw.toInt() : null,
    );
  }

  factory BookModel.fromEntity(Book book) {
    return BookModel(
      id: book.id,
      title: book.title,
      author: book.author,
      coverUrl: book.coverUrl,
      firstPublishYear: book.firstPublishYear,
    );
  }

  Map<String, dynamic> toLocalJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
      'firstPublishYear': firstPublishYear,
    };
  }
}
