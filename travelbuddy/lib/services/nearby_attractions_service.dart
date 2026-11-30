import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'dart:convert';

class NearbyAttraction {
  final String name;
  final String address;
  final double rating;
  final double? distanceKm;
  final String imageUrl;
  final String category;

  const NearbyAttraction({
    required this.name,
    required this.address,
    required this.rating,
    required this.distanceKm,
    required this.imageUrl,
    required this.category,
  });
}

class NearbyAttractionsService {
  static Future<bool> checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;
    return true;
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<List<NearbyAttraction>> fetchNearbyAttractions({
    required double latitude,
    required double longitude,
    int radius = 5000,
  }) => _fetchPages(
    {
      'generator': 'geosearch',
      'ggscoord': '$latitude|$longitude',
      'ggsradius': '$radius',
      'ggslimit': '25',
      'ggsnamespace': '0',
    },
    latitude: latitude,
    longitude: longitude,
  );

  // Searching Wikipedia articles by title with no location permission required
  static Future<List<NearbyAttraction>> searchAttractions(String query) async {
    if (query.trim().isEmpty) return [];
    return _fetchPages({
      'generator': 'search',
      'gsrsearch': query.trim(),
      'gsrnamespace': '0',
      'gsrlimit': '20',
    });
  }

  static Future<List<NearbyAttraction>> _fetchPages(
    Map<String, String> generator, {
    double? latitude,
    double? longitude,
  }) async {
    final url = Uri.https('en.wikipedia.org', '/w/api.php', {
      'action': 'query',
      'format': 'json',
      'formatversion': '2',
      'origin': '*',
      'prop': 'pageimages|coordinates|description',
      'piprop': 'thumbnail',
      'pithumbsize': '600',
      'pilimit': 'max',
      'colimit': 'max',
      ...generator,
    });
    final response = await http
        .get(
          url,
          headers: {
            'User-Agent': 'TravelBuddyApp/1.0 (Flutter; Educational Project)',
          },
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Request failed (HTTP ${response.statusCode})');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
    if (data['error'] != null) throw Exception('Wikipedia request failed');
    final pages = (data['query']?['pages'] as List? ?? [])
        .whereType<Map>()
        .toList();
    // Keeping geographic articles rather than unrelated search matches
    pages.removeWhere((page) => (page['coordinates'] as List? ?? []).isEmpty);
    pages.sort(
      (a, b) =>
          ((a['index'] as num?) ?? 0).compareTo((b['index'] as num?) ?? 0),
    );
    final results = pages.map((page) {
      final coords = (page['coordinates'] as List).first as Map;
      final lat = (coords['lat'] as num).toDouble();
      final lon = (coords['lon'] as num).toDouble();
      final distance = latitude != null && longitude != null
          ? Geolocator.distanceBetween(latitude, longitude, lat, lon) / 1000
          : null;
      return NearbyAttraction(
        name: page['title'] as String,
        address:
            page['description'] as String? ?? 'Location available in details',
        rating: 0,
        distanceKm: distance,
        imageUrl: page['thumbnail']?['source'] as String? ?? '',
        category: 'Attraction',
      );
    }).toList();
    if (latitude != null && longitude != null) {
      results.sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
    }
    return results;
  }
}
