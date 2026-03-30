enum ContentStatus { draft, published, scheduled }

class Content {
  final String id;
  final String title;
  final String excerpt;
  final String body;
  final ContentStatus status;
  final int views;
  final DateTime lastModified;
  final String? bookId;
  final String? authorId;

  Content({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.body,
    required this.status,
    required this.views,
    required this.lastModified,
    this.bookId,
    this.authorId,
  });

  factory Content.fromFirestore(String id, Map<String, dynamic> data) {
    return Content(
      id: id,
      title: data['title'] ?? '',
      excerpt: data['excerpt'] ?? '',
      body: data['body'] ?? '',
      status: ContentStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'draft'),
        orElse: () => ContentStatus.draft,
      ),
      views: data['views'] ?? 0,
      lastModified: (data['lastModified'] != null)
          ? (data['lastModified'] as dynamic).toDate()
          : DateTime.now(),
      bookId: data['bookId'],
      authorId: data['authorId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'excerpt': excerpt,
      'body': body,
      'status': status.name,
      'views': views,
      'lastModified': lastModified,
      if (bookId != null) 'bookId': bookId,
      if (authorId != null) 'authorId': authorId,
    };
  }
}
