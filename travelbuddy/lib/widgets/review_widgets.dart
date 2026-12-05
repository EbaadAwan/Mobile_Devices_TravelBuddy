import 'dart:io';

import 'package:flutter/material.dart';

import '../screens/review_screens.dart';
import '../services/review_service.dart';

class StarRatingDisplay extends StatelessWidget {
  const StarRatingDisplay({super.key, required this.rating, this.size = 18});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (index) {
      final star = index + 1;
      final icon = rating >= star - .25
          ? Icons.star_rounded
          : rating >= star - .75
          ? Icons.star_half_rounded
          : Icons.star_outline_rounded;
      return Icon(icon, size: size, color: Colors.amber);
    }),
  );
}

class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (index) {
      final stars = index + 1;
      return IconButton(
        onPressed: () => onChanged(stars),
        tooltip: '$stars star${stars == 1 ? '' : 's'}',
        padding: const EdgeInsets.symmetric(horizontal: 2),
        constraints: const BoxConstraints(),
        icon: Icon(
          stars <= value ? Icons.star_rounded : Icons.star_outline_rounded,
          size: 42,
          color: Colors.amber,
        ),
      );
    }),
  );
}

class VisitNoteTile extends StatelessWidget {
  const VisitNoteTile({super.key, required this.note, this.onDelete});

  final VisitNote note;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    StarRatingDisplay(rating: note.rating.toDouble(), size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Your rating · ${timeAgo(note.createdAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                PopupMenuButton<String>(
                  tooltip: 'Visit note options',
                  icon: Icon(
                    Icons.more_vert,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  onSelected: (_) => onDelete!(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 20),
                          SizedBox(width: 10),
                          Text('Delete visit note'),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (note.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(note.text, style: const TextStyle(height: 1.35)),
            ),
          ],
          if (note.photoPaths.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: note.photoPaths.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PhotoViewerScreen(
                        photoPaths: note.photoPaths,
                        initialIndex: index,
                      ),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      File(note.photoPaths[index]),
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 76,
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Private notes for this attraction. New notes can only be added from a
/// completed visit in the Trip Planner.
class VisitNotesSection extends StatelessWidget {
  const VisitNotesSection({super.key, required this.attractionName});

  final String attractionName;
  static const _previewCount = 3;

  void _openAll(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AllVisitNotesScreen(attractionName: attractionName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = VisitNotesStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final notes = store.notesFor(attractionName);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Your visit notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Private to this device. Add a note from a past planned visit.',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            if (notes.isEmpty)
              Text(
                'No visit notes saved for this place yet.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              for (final note in notes.take(_previewCount))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: VisitNoteTile(note: note),
                ),
              TextButton(
                onPressed: () => _openAll(context),
                child: Text('View all ${notes.length} visit notes'),
              ),
            ],
          ],
        );
      },
    );
  }
}

String timeAgo(DateTime date) {
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  if (diff.inDays < 7) {
    return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
  }
  if (diff.inDays < 30) {
    final weeks = diff.inDays ~/ 7;
    return '$weeks week${weeks == 1 ? '' : 's'} ago';
  }
  if (diff.inDays < 365) {
    final months = diff.inDays ~/ 30;
    return '$months month${months == 1 ? '' : 's'} ago';
  }
  final years = diff.inDays ~/ 365;
  return '$years year${years == 1 ? '' : 's'} ago';
}
