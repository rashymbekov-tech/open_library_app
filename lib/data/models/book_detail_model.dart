import '../../domain/entities/book.dart';
import '../../domain/entities/book_detail.dart';

class BookDetailModel extends BookDetail {
  const BookDetailModel({
    required super.id,
    required super.title,
    required super.author,
    super.coverUrl,
    super.firstPublishYear,
    super.description,
    super.subjects,
  });

  factory BookDetailModel.fromJson(Map<String, dynamic> json, Book fallback) {
    final rawTitle = (json['title'] as String?)?.trim();
    final title = (rawTitle != null && rawTitle.isNotEmpty)
        ? rawTitle
        : fallback.title;

    final description = _parseDescription(json['description']);

    final rawDate = (json['first_publish_date'] as String?)?.trim();
    final firstPublishYear = (rawDate != null && rawDate.isNotEmpty)
        ? rawDate
        : fallback.firstPublishYear?.toString();

    String? coverUrl = fallback.coverUrl;
    final covers = json['covers'];
    if (coverUrl == null && covers is List && covers.isNotEmpty) {
      final firstCover = covers.first;
      if (firstCover is int && firstCover > 0) {
        coverUrl = 'https://covers.openlibrary.org/b/id/$firstCover-M.jpg';
      }
    }

    final subjectsRaw = json['subjects'];
    final subjects = subjectsRaw is List
        ? subjectsRaw
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .take(6)
            .toList()
        : const <String>[];

    return BookDetailModel(
      id: fallback.id,
      title: title,
      author: fallback.author,
      coverUrl: coverUrl,
      firstPublishYear: firstPublishYear,
      description: description,
      subjects: subjects,
    );
  }

  static String? _parseDescription(dynamic raw) {
    if (raw is String) {
      final trimmed = raw.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    if (raw is Map<String, dynamic>) {
      final value = raw['value'];
      if (value is String) {
        final trimmed = value.trim();
        return trimmed.isEmpty ? null : trimmed;
      }
    }
    return null;
  }
}
