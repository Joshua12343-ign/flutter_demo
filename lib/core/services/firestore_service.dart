import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_demo/features/authors/models/author.dart';
import 'package:flutter_demo/features/content/models/content.dart';
import 'package:flutter_demo/features/books/models/book.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Authors ---
  Stream<List<Author>> streamAuthors() {
    return _db
        .collection('authors')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Author.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> clearAuthors() async {
    final snapshot = await _db.collection('authors').get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> createAuthor(Author author) async {
    await _db.collection('authors').add(author.toFirestore());
  }

  // --- Books ---
  Stream<List<Book>> streamBooksByAuthor(String authorId) {
    return _db
        .collection('books')
        .where('authorId', isEqualTo: authorId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Book.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<Book?> getBook(String id) async {
    final doc = await _db.collection('books').doc(id).get();
    if (!doc.exists) return null;
    return Book.fromFirestore(doc.id, doc.data()!);
  }

  Future<void> createBook(Book book) async {
    await _db.collection('books').add(book.toFirestore());
  }

  Future<void> updateBook(Book book) async {
    await _db.collection('books').doc(book.id).update(book.toFirestore());
  }

  Future<void> deleteBook(String id) async {
    await _db.collection('books').doc(id).delete();
  }

  // --- Content ---
  Stream<List<Content>> streamContent() {
    return _db
        .collection('content')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Content.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  // Stream content for a specific book
  Stream<List<Content>> streamContentByBook(String bookId) {
    return _db
        .collection('content')
        .where('bookId', isEqualTo: bookId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Content.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  // Stream content for a specific author
  Stream<List<Content>> streamContentByAuthor(String authorId) {
    return _db
        .collection('content')
        .where('authorId', isEqualTo: authorId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Content.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<String> createContent(Content content) async {
    final docRef = await _db.collection('content').add(content.toFirestore());
    return docRef.id;
  }

  Future<void> updateContent(Content content) async {
    await _db
        .collection('content')
        .doc(content.id)
        .update(content.toFirestore());
  }

  Future<void> deleteContent(String id) async {
    await _db.collection('content').doc(id).delete();
  }

  // --- Seeding Helper (Removed as per user request) ---
  Future<void> seedInitialData() async {
    // No-op: Automatic seeding disabled.
  }
}
