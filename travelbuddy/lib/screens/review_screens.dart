import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/review_service.dart';
import '../widgets/review_widgets.dart';

/// Lists the device owner's private notes for one attraction.
class AllVisitNotesScreen extends StatelessWidget {
  const AllVisitNotesScreen({super.key, required this.attractionName});

  final String attractionName;

  Future<void> _deleteNote(BuildContext context, VisitNote note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete visit note?'),
        content: const Text(
          'This permanently removes the note and its photos from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await VisitNotesStore.instance.deleteNote(note);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visit note deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = VisitNotesStore.instance;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your visit notes'),
            Text(
              attractionName,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final notes = service.notesFor(attractionName);
          return ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
            children: [
              Text(
                'Private to this device. Add a note from a past planned visit.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (notes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No visit notes saved for this place.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final note in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: VisitNoteTile(
                      note: note,
                      onDelete: () => _deleteNote(context, note),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// Creates one private memory/note after a completed planned visit.
class WriteVisitNoteScreen extends StatefulWidget {
  const WriteVisitNoteScreen({
    super.key,
    required this.attractionName,
    required this.visitAt,
  });

  final String attractionName;
  final DateTime visitAt;

  @override
  State<WriteVisitNoteScreen> createState() => _WriteVisitNoteScreenState();
}

class _WriteVisitNoteScreenState extends State<WriteVisitNoteScreen> {
  static const _maxPhotos = 4;
  static const _minTextLength = 10;
  static const _ratingWords = ['', 'Poor', 'Okay', 'Good', 'Great', 'Loved it'];

  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _photos = [];
  int _rating = 0;
  bool _ratingMissing = false;
  bool _isSaving = false;

  bool get _hasChanges =>
      _rating > 0 || _textController.text.trim().isNotEmpty || _photos.isNotEmpty;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _choosePhotoSource() async {
    if (_photos.length >= _maxPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can add up to 4 photos.')),
      );
      return;
    }
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final remaining = _maxPhotos - _photos.length;
      final picked = source == ImageSource.camera
          ? await _pickCameraPhoto()
          : await _picker.pickMultiImage(
              maxWidth: 1600,
              imageQuality: 75,
              limit: remaining,
            );
      if (picked.isNotEmpty && mounted) {
        setState(() => _photos.addAll(picked.take(remaining)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the photo picker.')),
        );
      }
    }
  }

  Future<List<XFile>> _pickCameraPhoto() async {
    final photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      imageQuality: 75,
    );
    return photo == null ? [] : [photo];
  }

  Future<void> _save() async {
    final formValid = _formKey.currentState!.validate();
    setState(() => _ratingMissing = _rating == 0);
    if (!formValid || _rating == 0) return;

    setState(() => _isSaving = true);
    try {
      await VisitNotesStore.instance.addNote(
        attractionName: widget.attractionName,
        rating: _rating,
        text: _textController.text,
        photoPaths: _photos.map((photo) => photo.path).toList(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save your visit note.')),
        );
      }
    }
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard visit note?'),
        content: const Text('Your rating, note, and photos will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final visitDate = MaterialLocalizations.of(context).formatMediumDate(widget.visitAt);
    return PopScope(
      canPop: !_hasChanges || _isSaving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || !await _confirmDiscard()) return;
        if (mounted) Navigator.of(context).pop(false);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Add visit note')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
            children: [
              Text(
                widget.attractionName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('Visit completed on $visitDate'),
              const SizedBox(height: 20),
              const Text('Your personal rating', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(
                children: [
                  StarRatingInput(
                    value: _rating,
                    onChanged: (stars) => setState(() {
                      _rating = stars;
                      _ratingMissing = false;
                    }),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _ratingWords[_rating],
                    style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (_ratingMissing)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Please choose a personal rating.',
                    style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _textController,
                minLines: 4,
                maxLines: 8,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Your visit note',
                  hintText: 'What would you like to remember about this place?',
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                ),
                validator: (value) => (value ?? '').trim().length < _minTextLength
                    ? 'Please write at least $_minTextLength characters.'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(child: Text('Photos', style: TextStyle(fontWeight: FontWeight.bold))),
                  Text('$_photosLengthLabel', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _photos.length; i++)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(File(_photos[i].path), width: 84, height: 84, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: InkWell(
                            onTap: () => setState(() => _photos.removeAt(i)),
                            child: const CircleAvatar(
                              radius: 11,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (_photos.length < _maxPhotos)
                    InkWell(
                      onTap: _choosePhotoSource,
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: primary.withValues(alpha: 0.6)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: primary),
                            const SizedBox(height: 4),
                            Text('Add', style: TextStyle(color: primary, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.bookmark_add_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save visit note'),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _photosLengthLabel => '${_photos.length}/$_maxPhotos';
}

class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({
    super.key,
    required this.photoPaths,
    this.initialIndex = 0,
  });

  final List<String> photoPaths;
  final int initialIndex;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
    body: PageView.builder(
      controller: _controller,
      itemCount: widget.photoPaths.length,
      itemBuilder: (_, index) => InteractiveViewer(
        child: Center(
          child: Image.file(
            File(widget.photoPaths[index]),
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined, color: Colors.white, size: 48),
          ),
        ),
      ),
    ),
  );
}
