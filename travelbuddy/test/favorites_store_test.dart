import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelbuddy/features/discovery/destination.dart';
import 'package:travelbuddy/services/favorites_store.dart';

void main() {
  test('favourite destinations are saved and restored locally', () async {
    SharedPreferences.setMockInitialValues({});
    const destination = Destination(
      name: 'Royal Ontario Museum',
      location: 'Toronto, Ontario',
      rating: 4.5,
      distance: '2 km away',
      description: 'A museum with art, culture, and natural history.',
      imageUrl: 'https://example.com/rom.jpg',
      hours: '10:00 AM - 5:30 PM',
    );

    await FavoritesStore.instance.saveDestinations([destination]);
    final restored = await FavoritesStore.instance.loadDestinations();

    expect(restored, isNotNull);
    expect(restored, hasLength(1));
    expect(restored!.single.name, destination.name);
    expect(restored.single.location, destination.location);
    expect(restored.single.imageUrl, destination.imageUrl);
  });
}
