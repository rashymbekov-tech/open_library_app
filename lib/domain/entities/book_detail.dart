class BookDetail {
  const BookDetail({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.firstPublishYear,
    this.description,
    this.subjects = const [],
  });

  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final String? firstPublishYear;
  final String? description;
  final List<String> subjects;
}
