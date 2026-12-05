import 'package:flutter/material.dart';

import '../features/discovery/destination.dart';
import '../services/nearby_attractions_service.dart';
import '../services/recently_viewed_store.dart';
import '../theme/travel_theme.dart';
import '../widgets/destination_widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onAddToTrip,
    required this.onOpenFavorites,
    required this.onOpenPlanner,
    required this.onBackHome,
  });
  final Set<String> favorites;
  final ValueChanged<Destination> onToggleFavorite;
  final ValueChanged<Destination> onAddToTrip;
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenPlanner;
  final VoidCallback onBackHome;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  bool _loading = false;
  bool _isTextSearch = false;
  bool _hasSearched = false;
  String _query = '';
  String? _error;
  int _requestId = 0;
  List<NearbyAttraction> _results = [];
  List<Destination> _recentlyViewed = [];
  bool _loadingRecent = true;

  @override
  void initState() {
    super.initState();
    _loadRecentlyViewed();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecentlyViewed() async {
    try {
      final recent = await RecentlyViewedStore.instance.load();
      if (!mounted) return;
      setState(() {
        _recentlyViewed = recent;
        _loadingRecent = false;
      });
    } catch (_) {
      // A database error must not prevent the rest of Home from working.
      if (mounted) setState(() => _loadingRecent = false);
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _requestId++;
    setState(() {
      _loading = false;
      _isTextSearch = false;
      _hasSearched = false;
      _error = null;
      _results = [];
    });
  }

  Future<void> _search(String value) async {
    final query = value.trim();
    if (query.isEmpty) return _clearSearch();
    FocusScope.of(context).unfocus();
    await _load(textQuery: query);
  }

  Future<void> _findNearby() async {
    _searchController.clear();
    await _load();
  }

  Future<void> _load({String? textQuery}) async {
    final request = ++_requestId;
    setState(() {
      _loading = true;
      _isTextSearch = textQuery != null;
      _query = textQuery ?? '';
      _error = null;
      _results = [];
      _hasSearched = true;
    });
    try {
      final List<NearbyAttraction> results;
      if (textQuery != null) {
        results = await NearbyAttractionsService.searchAttractions(textQuery);
      } else {
        if (!await NearbyAttractionsService.checkLocationPermission()) {
          throw Exception('Enable GPS and allow location access.');
        }
        final position = await NearbyAttractionsService.getCurrentPosition();
        if (position == null) throw Exception('Unable to get your location.');
        results = await NearbyAttractionsService.fetchNearbyAttractions(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
      if (!mounted || request != _requestId) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _requestId) return;
      setState(() {
        _error = 'Unable to load attractions. $error';
        _loading = false;
      });
    }
  }

  Destination _destination(NearbyAttraction attraction) => Destination(
    name: attraction.name,
    location: attraction.address.isEmpty
        ? attraction.category
        : attraction.address,
    rating: attraction.rating,
    distance: attraction.distanceKm == null
        ? 'Distance unavailable'
        : '${attraction.distanceKm!.toStringAsFixed(1)} km',
    description: attraction.address,
    imageUrl: attraction.imageUrl,
  );

  Future<void> _openDestinationDetails(Destination destination) async {
    await showDestinationDetails(
      context,
      destination,
      onBackHome: widget.onBackHome,
    );
    await _loadRecentlyViewed();
  }

  Widget _card(Destination destination) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DestinationCard(
      destination: destination,
      isFavorite: widget.favorites.contains(destination.name),
      onToggleFavorite: () => widget.onToggleFavorite(destination),
      onAddToTrip: () => widget.onAddToTrip(destination),
      onTap: () => _openDestinationDetails(destination),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final visible = _results.map(_destination).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
      children: [
        Text(
          'Discover places near you',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          _hasSearched && !_isTextSearch
              ? 'Showing places near your current location.'
              : 'Use your current location to find nearby attractions.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          onSubmitted: _search,
          decoration: InputDecoration(
            hintText: 'Search attractions or places',
            prefixIcon: IconButton(
              tooltip: 'Search',
              icon: const Icon(Icons.search),
              onPressed: () => _search(_searchController.text),
            ),
            suffixIcon: _searchController.text.isEmpty && !_isTextSearch
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: _clearSearch,
                  ),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _loading ? null : _findNearby,
          icon: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text(
            _loading && !_isTextSearch
                ? 'Finding...'
                : 'Find Nearby Attractions',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: travelCyan,
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          ),
        if (_hasSearched && !_loading && _error == null && visible.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _isTextSearch
                  ? 'No places found for "$_query". Try a different name.'
                  : 'No nearby attractions found.',
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                _hasSearched
                    ? (_isTextSearch
                          ? 'Search results (${visible.length})'
                          : 'Nearby attractions (${visible.length})')
                    : 'Recently viewed',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: widget.onOpenFavorites,
              icon: const Icon(Icons.favorite_border, size: 18),
              label: const Text('Favourites'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (!_hasSearched)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Tap “Find Nearby Attractions” to use your current location.',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (!_hasSearched && _loadingRecent)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (!_hasSearched && !_loadingRecent && _recentlyViewed.isEmpty)
          const EmptyState(
            icon: Icons.history,
            title: 'No recently viewed attractions',
            message: 'Open an attraction to see it here after you return.',
          ),
        ...(_hasSearched ? visible : _recentlyViewed).map(_card),
        OutlinedButton.icon(
          onPressed: widget.onOpenPlanner,
          icon: const Icon(Icons.calendar_month_outlined),
          label: const Text('Plan a trip'),
          style: OutlinedButton.styleFrom(foregroundColor: travelCyan),
        ),
      ],
    );
  }
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onAddToTrip,
    required this.onBackHome,
  });
  final List<Destination> favorites;
  final ValueChanged<Destination> onToggleFavorite;
  final ValueChanged<Destination> onAddToTrip;
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      Text(
        'Your favourite places',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        'Keep the places you want to visit in one convenient list.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 16),
      if (favorites.isEmpty)
        const EmptyState(
          icon: Icons.favorite_border,
          title: 'No favourites yet',
          message: 'Tap the heart on an attraction to save it here.',
        )
      else
        ...favorites.map(
          (destination) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DestinationCard(
              destination: destination,
              isFavorite: true,
              onToggleFavorite: () => onToggleFavorite(destination),
              onAddToTrip: () => onAddToTrip(destination),
              onTap: () => showDestinationDetails(
                context,
                destination,
                onBackHome: onBackHome,
              ),
            ),
          ),
        ),
    ],
  );
}
