import 'package:flutter/material.dart';
import 'package:flutter_demo/core/theme/app_theme.dart';
import 'package:flutter_demo/features/content/models/content.dart';
import 'package:flutter_demo/features/books/models/book.dart';
import 'package:flutter_demo/core/services/firestore_service.dart';
import 'package:flutter_demo/features/auth/services/firebase_auth_service.dart';

class EditorScreen extends StatefulWidget {
  final Content? content;
  final String? bookIdForNewChapter;

  const EditorScreen({super.key, this.content, this.bookIdForNewChapter});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _firestoreService = FirestoreService();
  late TextEditingController _titleController;
  late TextEditingController _bodyController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.content?.title ?? '');
    _bodyController = TextEditingController(text: widget.content?.body ?? '');
  }

  Future<void> _saveContent() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) return;

    final newContent = Content(
      id: widget.content?.id ?? '',
      title: title,
      excerpt: body.length > 100 ? '${body.substring(0, 97)}...' : body,
      body: body,
      // If it's a chapter, start as draft, otherwise draft or published (for standalone posts)
      status: widget.bookIdForNewChapter != null
          ? ContentStatus.draft
          : ContentStatus.published,
      views: widget.content?.views ?? 0,
      lastModified: DateTime.now(),
      bookId: widget.bookIdForNewChapter ?? widget.content?.bookId,
      authorId:
          widget.content?.authorId ?? FirebaseAuthService().currentUser?.uid,
    );

    if (widget.content == null) {
      final newChapterId = await _firestoreService.createContent(newContent);

      // If adding a chapter to a book, update the book's chapter list
      if (widget.bookIdForNewChapter != null) {
        final book = await _firestoreService.getBook(
          widget.bookIdForNewChapter!,
        );
        if (book != null) {
          final updatedChapters = List<String>.from(book.chapters)
            ..add(newChapterId);
          final updatedBook = Book(
            id: book.id,
            authorId: book.authorId,
            title: book.title,
            isPublished: book.isPublished,
            chapters: updatedChapters,
            lastModified: DateTime.now(),
          );
          await _firestoreService.updateBook(updatedBook);
        }
      }
    } else {
      await _firestoreService.updateContent(newContent);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(widget.content == null ? 'Draft New Story' : 'Edit Story'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveContent,
            child: const Text(
              'PUBLISH',
              style: TextStyle(
                color: AppTheme.accentColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Story Title...',
                hintStyle: TextStyle(color: AppTheme.textSecondary),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                fillColor: Colors.transparent,
              ),
            ),
            const Divider(color: Colors.black12, thickness: 1),
            Expanded(
              child: TextField(
                controller: _bodyController,
                maxLines: null,
                style: const TextStyle(
                  fontSize: 18,
                  color: AppTheme.textPrimary,
                  height: 1.6,
                ),
                decoration: const InputDecoration(
                  hintText: 'Start writing your story...',
                  hintStyle: TextStyle(color: AppTheme.textSecondary),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  fillColor: Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
