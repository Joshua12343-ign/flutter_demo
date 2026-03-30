import 'package:flutter/material.dart';
import 'package:flutter_demo/core/theme/app_theme.dart';
import 'package:flutter_demo/features/authors/models/author.dart';
import 'package:flutter_demo/core/services/firestore_service.dart';

class AuthorEditorScreen extends StatefulWidget {
  final Author? author;

  const AuthorEditorScreen({super.key, this.author});

  @override
  State<AuthorEditorScreen> createState() => _AuthorEditorScreenState();
}

class _AuthorEditorScreenState extends State<AuthorEditorScreen> {
  final _firestoreService = FirestoreService();
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _avatarSeedController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.author?.name ?? '');
    _bioController = TextEditingController(text: widget.author?.bio ?? '');
    // Extract seed from URL if possible, otherwise empty
    _avatarSeedController = TextEditingController(
      text: widget.author?.avatarUrl.split('seed=').last ?? '',
    );
  }

  Future<void> _saveAuthor() async {
    final name = _nameController.text.trim();
    final bio = _bioController.text.trim();
    final seed = _avatarSeedController.text.trim().isEmpty ? name : _avatarSeedController.text.trim();

    if (name.isEmpty) return;

    setState(() => _isSaving = true);

    final avatarUrl = 'https://api.dicebear.com/7.x/avataaars/png?seed=$seed';

    final author = Author(
      id: widget.author?.id ?? '',
      name: name,
      bio: bio,
      avatarUrl: avatarUrl,
      publications: widget.author?.publications ?? [],
      followers: widget.author?.followers ?? 0,
    );

    try {
      if (widget.author == null) {
        await _firestoreService.createAuthor(author);
      } else {
        // Update logic (can be added to FirestoreService similarly)
        await _firestoreService.createAuthor(author); // For now just creating
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving author: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(widget.author == null ? 'New Author' : 'Edit Author'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_isSaving)
            const Center(child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            ))
          else
            TextButton(
              onPressed: _saveAuthor,
              child: const Text('SAVE', style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold)),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Author Name', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18),
              decoration: const InputDecoration(
                hintText: 'Enter name...',
                hintStyle: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Biography', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
            TextField(
              controller: _bioController,
              maxLines: 3,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'Short bio...',
                hintStyle: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Avatar Seed (Optional)', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
            TextField(
              controller: _avatarSeedController,
              style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'e.g. Happy, Cool...',
                hintStyle: TextStyle(color: AppTheme.textSecondary),
                helperText: 'We use Dicebear to generate a unique avatar based on this text.',
                helperStyle: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
