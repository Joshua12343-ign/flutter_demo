import 'package:flutter/material.dart';
import 'package:flutter_demo/core/theme/app_theme.dart';
import 'package:flutter_demo/core/widgets/glass_container.dart';
import 'package:flutter_demo/features/books/models/book.dart';
import 'package:flutter_demo/features/content/models/content.dart';
import 'package:flutter_demo/core/services/firestore_service.dart';
import 'package:flutter_demo/features/content/screens/editor_screen.dart';

class BookEditorScreen extends StatefulWidget {
  final Book book;

  const BookEditorScreen({super.key, required this.book});

  @override
  State<BookEditorScreen> createState() => _BookEditorScreenState();
}

class _BookEditorScreenState extends State<BookEditorScreen> {
  final _firestoreService = FirestoreService();
  late TextEditingController _titleController;
  late Stream<List<Content>> _chaptersStream;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _chaptersStream = _firestoreService.streamContentByBook(widget.book.id);
  }

  Future<void> _saveBookTitle() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final updatedBook = Book(
      id: widget.book.id,
      authorId: widget.book.authorId,
      title: title,
      isPublished: widget.book.isPublished,
      chapters: widget.book.chapters,
      lastModified: DateTime.now(),
    );
    await _firestoreService.updateBook(updatedBook);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Title saved.')));
  }

  Future<void> _togglePublishStatus(bool currentStatus) async {
    // 1. Update the Book
    final updatedBook = Book(
      id: widget.book.id,
      authorId: widget.book.authorId,
      title: widget.book.title,
      isPublished: !currentStatus,
      chapters: widget.book.chapters,
      lastModified: DateTime.now(),
    );
    await _firestoreService.updateBook(updatedBook);

    // 2. Update all chapters belonging to this book
    final chaptersSnapshot = await _firestoreService
        .streamContentByBook(widget.book.id)
        .first;
    for (var chapter in chaptersSnapshot) {
      final updatedChapter = Content(
        id: chapter.id,
        title: chapter.title,
        excerpt: chapter.excerpt,
        body: chapter.body,
        status: !currentStatus ? ContentStatus.published : ContentStatus.draft,
        views: chapter.views,
        lastModified: DateTime.now(),
        bookId: chapter.bookId,
      );
      await _firestoreService.updateContent(updatedChapter);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Book'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.secondaryColor, AppTheme.backgroundColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 100),
            GlassContainer(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Book Title',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _titleController,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Enter title...',
                            hintStyle: TextStyle(color: AppTheme.textSecondary),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.save,
                          color: AppTheme.accentColor,
                        ),
                        onPressed: _saveBookTitle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Chapters',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditorScreen(
                          // Pass an empty content with the correct bookId
                          bookIdForNewChapter: widget.book.id,
                        ),
                      ),
                    );
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 18),
                      SizedBox(width: 4),
                      Text('ADD CHAPTER'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<List<Content>>(
                stream: _chaptersStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final chapters = snapshot.data ?? [];

                  if (chapters.isEmpty) {
                    return const Center(
                      child: Text(
                        'No chapters yet.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: chapters.length,
                    itemBuilder: (context, index) {
                      final chapter = chapters[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GlassContainer(
                          padding: const EdgeInsets.all(16),
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Text(
                                'Ch ${index + 1}',
                                style: const TextStyle(
                                  color: AppTheme.accentColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(
                                width: 150,
                                child: Text(
                                  chapter.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  size: 20,
                                  color: AppTheme.textSecondary,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          EditorScreen(content: chapter),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () {
                                  // 1. Delete Chapter
                                  _firestoreService.deleteContent(chapter.id);
                                  // 2. Remove Chapter ID from Book
                                  final newChapterIds = List<String>.from(
                                    widget.book.chapters,
                                  )..remove(chapter.id);
                                  final updatedBook = Book(
                                    id: widget.book.id,
                                    authorId: widget.book.authorId,
                                    title: widget.book.title,
                                    isPublished: widget.book.isPublished,
                                    chapters: newChapterIds,
                                    lastModified: DateTime.now(),
                                  );
                                  _firestoreService.updateBook(updatedBook);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            StreamBuilder<List<Book>>(
              stream: _firestoreService.streamBooksByAuthor(
                widget.book.authorId,
              ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox.shrink();
                final currentBook = snapshot.data!.firstWhere(
                  (b) => b.id == widget.book.id,
                  orElse: () => widget.book,
                );

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentBook.isPublished
                          ? Colors.orangeAccent
                          : AppTheme.accentColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () =>
                        _togglePublishStatus(currentBook.isPublished),
                    child: Text(
                      currentBook.isPublished
                          ? 'UNPUBLISH BOOK'
                          : 'PUBLISH BOOK',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
