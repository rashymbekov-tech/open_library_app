class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.firstPublishYear,
  });

  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final int? firstPublishYear;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Book && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
