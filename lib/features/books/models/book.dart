import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String id;
  final String authorId;
  final String title;
  final bool isPublished;
  final List<String> chapters; // List of Content IDs
  final DateTime lastModified;

  Book({
    required this.id,
    required this.authorId,
    required this.title,
    required this.isPublished,
    required this.chapters,
    required this.lastModified,
  });

  factory Book.fromFirestore(String id, Map<String, dynamic> data) {
    return Book(
      id: id,
      authorId: data['authorId'] ?? '',
      title: data['title'] ?? '',
      isPublished: data['isPublished'] ?? false,
      chapters: List<String>.from(data['chapters'] ?? []),
      lastModified: (data['lastModified'] != null)
          ? (data['lastModified'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'title': title,
      'isPublished': isPublished,
      'chapters': chapters,
      'lastModified': lastModified,
    };
  }
}
