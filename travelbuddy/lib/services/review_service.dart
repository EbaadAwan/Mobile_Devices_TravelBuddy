import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A private memory recorded after a planned visit. It is never uploaded or
/// shared with another user.
class VisitNote {
  const VisitNote({
    required this.id,
    required this.attractionName,
    required this.rating,
    required this.text,
    required this.createdAt,
    this.photoPaths = const [],
  });

  final String id;
  final String attractionName;
  final int rating;
  final String text;
  final DateTime createdAt;
  final List<String> photoPaths;

  Map<String, dynamic> toJson() => {
    'id': id,
    'attractionName': attractionName,
    'rating': rating,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'photoPaths': photoPaths,
  };

  factory VisitNote.fromJson(Map<String, dynamic> json) => VisitNote(
    id: json['id'] as String,
    attractionName: json['attractionName'] as String,
    rating: (json['rating'] as num?)?.toInt().clamp(1, 5) ?? 1,
    text: json['text'] as String? ?? '',
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    photoPaths:
        (json['photoPaths'] as List?)?.whereType<String>().toList() ??
        const [],
  );
}

/// Device-local storage for private visit notes and their photo copies.
class VisitNotesStore extends ChangeNotifier {
  VisitNotesStore._() {
    load();
  }

  static final VisitNotesStore instance = VisitNotesStore._();
  static const _notesKey = 'travelbuddy_visit_notes_v1';

  final List<VisitNote> _notes = [];
  Future<void>? _loading;

  Future<void> load() => _loading ??= _loadFromStorage();

  Future<void> _loadFromStorage() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString(_notesKey);
      if (saved != null) {
        final entries = jsonDecode(saved) as List;
        _notes
          ..clear()
          ..addAll(
            entries.map(
              (item) => VisitNote.fromJson(
                (item as Map).cast<String, dynamic>(),
              ),
            ),
          );
      }
    } catch (error) {
      debugPrint('VisitNotesStore: could not load saved notes: $error');
    }
    notifyListeners();
  }

  List<VisitNote> notesFor(String attractionName) {
    final notes = [
      ..._notes.where((note) => note.attractionName == attractionName),
    ];
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _notesKey,
      jsonEncode(_notes.map((note) => note.toJson()).toList()),
    );
  }

  Future<VisitNote> addNote({
    required String attractionName,
    required int rating,
    required String text,
    List<String> photoPaths = const [],
  }) async {
    await load();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final note = VisitNote(
      id: id,
      attractionName: attractionName,
      rating: rating.clamp(1, 5),
      text: text.trim(),
      createdAt: DateTime.now(),
      photoPaths: await _copyPhotosToAppFolder(id, photoPaths),
    );
    _notes.add(note);
    notifyListeners();
    await _save();
    return note;
  }

  Future<void> deleteNote(VisitNote note) async {
    _notes.removeWhere((item) => item.id == note.id);
    notifyListeners();
    await _save();
    for (final path in note.photoPaths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // The note was removed even if an orphaned photo cannot be deleted.
      }
    }
  }

  Future<List<String>> _copyPhotosToAppFolder(
    String noteId,
    List<String> paths,
  ) async {
    if (paths.isEmpty) return const [];
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory('${documents.path}/visit_note_photos');
    if (!await folder.exists()) await folder.create(recursive: true);

    final saved = <String>[];
    for (var index = 0; index < paths.length; index++) {
      final source = File(paths[index]);
      if (!await source.exists()) continue;
      final dot = source.path.lastIndexOf('.');
      final extension = dot >= 0 ? source.path.substring(dot) : '.jpg';
      final copy = await source.copy('${folder.path}/${noteId}_$index$extension');
      saved.add(copy.path);
    }
    return saved;
  }
}
