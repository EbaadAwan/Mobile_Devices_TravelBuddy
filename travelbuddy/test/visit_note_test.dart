import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/services/review_service.dart';

void main() {
  test('a private visit note survives JSON serialization', () {
    final original = VisitNote(
      id: 'note-123',
      attractionName: 'Oshawa Museum',
      rating: 5,
      text: 'The guided tour was worth the visit.',
      createdAt: DateTime(2027, 2, 1, 14),
      photoPaths: const ['/notes/photo.jpg'],
    );

    final restored = VisitNote.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.attractionName, original.attractionName);
    expect(restored.rating, original.rating);
    expect(restored.text, original.text);
    expect(restored.photoPaths, original.photoPaths);
  });
}
