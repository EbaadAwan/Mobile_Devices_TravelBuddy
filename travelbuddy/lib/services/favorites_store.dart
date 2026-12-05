import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../features/discovery/destination.dart';

/// Persists complete favourite destinations so they can be shown again after
/// the app restarts, including attractions discovered from Wikipedia.
class FavoritesStore {
  FavoritesStore._();

  static final FavoritesStore instance = FavoritesStore._();
  static const _destinationsKey = 'favorite_destinations_v2';
  static const _legacyNamesKey = 'favorite_attraction_names';

  Future<List<Destination>?> loadDestinations() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_destinationsKey);
    if (raw == null) return null;
    try {
      final entries = jsonDecode(raw) as List;
      return entries
          .whereType<Map>()
          .map((entry) => _fromJson(Map<String, dynamic>.from(entry)))
          .toList(growable: false);
    } catch (_) {
      return null;
    }
  }

  /// Used only to retain existing sample favourites from earlier app versions.
  Future<Set<String>?> loadLegacyNames() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_legacyNamesKey)?.toSet();
  }

  Future<void> saveDestinations(Iterable<Destination> destinations) async {
    final unique = <String, Destination>{
      for (final destination in destinations) destination.name: destination,
    };
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(
      _destinationsKey,
      jsonEncode(unique.values.map(_toJson).toList()),
    )) {
      throw StateError('Unable to save favourites on this device.');
    }
  }

  Map<String, dynamic> _toJson(Destination destination) => {
    'name': destination.name,
    'location': destination.location,
    'rating': destination.rating,
    'distance': destination.distance,
    'description': destination.description,
    'imageUrl': destination.imageUrl,
    'hours': destination.hours,
  };

  Destination _fromJson(Map<String, dynamic> json) => Destination(
    name: json['name'] as String,
    location: json['location'] as String? ?? '',
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    distance: json['distance'] as String? ?? 'Distance unavailable',
    description: json['description'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    hours: json['hours'] as String? ?? 'Hours unavailable',
  );
}
