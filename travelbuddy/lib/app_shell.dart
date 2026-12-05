import 'package:flutter/material.dart';

import 'features/discovery/destination.dart';
import 'features/trips/trip_editor_dialog.dart';
import 'features/trips/trip_planner_screen.dart';
import 'features/trips/trip_store.dart';
import 'screens/discovery_pages.dart';
import 'services/app_settings_store.dart';
import 'services/favorites_store.dart';
import 'services/travel_notification_service.dart';
import 'theme/travel_theme.dart';

class TravelBuddyShell extends StatefulWidget {
  const TravelBuddyShell({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });

  final TravelBuddySettings settings;
  final ValueChanged<TravelBuddySettings> onSettingsChanged;

  @override
  State<TravelBuddyShell> createState() => _TravelBuddyShellState();
}

class _TravelBuddyShellState extends State<TravelBuddyShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final Set<String> _favoriteNames = {};
  final Map<String, Destination> _knownDestinations = {
    for (final destination in sampleDestinations) destination.name: destination,
  };
  int _selectedTab = 0;
  bool _showingSettings = false;
  Future<void>? _favoritesLoading;

  @override
  void initState() {
    super.initState();
    _favoritesLoading = _loadFavorites();
    TripStore.instance.load();
    TravelNotificationService.instance
        .initialize(
          onSelectTab: (index) {
            if (mounted) setState(() => _selectedTab = index);
          },
        )
        .catchError((Object error) {
          debugPrint('Notifications unavailable: $error');
        });
  }

  Future<void> _loadFavorites() async {
    final saved = await FavoritesStore.instance.loadDestinations();
    final legacyNames = saved == null
        ? await FavoritesStore.instance.loadLegacyNames()
        : null;
    if (!mounted || (saved == null && legacyNames == null)) return;
    setState(() {
      for (final destination in saved ?? const <Destination>[]) {
        _knownDestinations[destination.name] = destination;
      }
      _favoriteNames
        ..clear()
        ..addAll(saved?.map((destination) => destination.name) ?? legacyNames!);
    });
  }

  List<Destination> get _favorites => _knownDestinations.values
      .where((destination) => _favoriteNames.contains(destination.name))
      .toList();

  Future<void> _toggleFavorite(Destination destination) async {
    await _favoritesLoading;
    if (!mounted) return;
    _knownDestinations[destination.name] = destination;
    final added = !_favoriteNames.contains(destination.name);
    setState(() {
      if (added) {
        _favoriteNames.add(destination.name);
      } else {
        _favoriteNames.remove(destination.name);
      }
    });
    try {
      await FavoritesStore.instance.saveDestinations(_favorites);
    } catch (_) {
      if (mounted) {
        setState(() {
          if (added) {
            _favoriteNames.remove(destination.name);
          } else {
            _favoriteNames.add(destination.name);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this favourite.')),
        );
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              added ? 'Saved to favourites.' : 'Removed from favourites.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
    if (added) {
      try {
        await TravelNotificationService.instance.notifyFavoriteSaved(
          destination.name,
        );
      } catch (error) {
        debugPrint('Favourite notification failed: $error');
      }
    }
  }

  Future<void> _addStop(Destination destination) async {
    final saved = await TripEditorDialog.open(
      context,
      destinationName: destination.name,
      destinationLocation: destination.location,
    );
    if (saved && mounted) setState(() => _selectedTab = 2);
  }

  void _showDestinationPicker() {
    final favorites = _favorites;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                'Choose a favourite',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            if (favorites.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 42,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'No favourite places yet',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Save an attraction from Home, then add it to a planned visit here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _selectTab(0);
                      },
                      icon: const Icon(Icons.home_outlined),
                      label: const Text('Go to Home'),
                    ),
                  ],
                ),
              )
            else
              ...favorites.map(
                (destination) => ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.redAccent),
                  title: Text(destination.name),
                  subtitle: Text(destination.location),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _addStop(destination);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _selectTab(int index) => setState(() {
    _selectedTab = index;
    _showingSettings = false;
  });

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        favorites: _favoriteNames,
        onToggleFavorite: _toggleFavorite,
        onAddToTrip: _addStop,
        onOpenFavorites: () => _selectTab(1),
        onOpenPlanner: () => _selectTab(2),
        onBackHome: () => _selectTab(0),
      ),
      FavoritesPage(
        favorites: _favorites,
        onToggleFavorite: _toggleFavorite,
        onAddToTrip: _addStop,
        onBackHome: () => _selectTab(0),
      ),
      TripPlannerFeature(onAddDestination: _showDestinationPicker),
    ];
    return Scaffold(
      key: _scaffoldKey,
      drawer: _NavigationDrawer(
        selectedTab: _selectedTab,
        showingSettings: _showingSettings,
        onSelectTab: (index) {
          Navigator.pop(context);
          _selectTab(index);
        },
        onOpenSettings: () {
          Navigator.pop(context);
          setState(() => _showingSettings = true);
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: _showingSettings
                  ? 'Settings'
                  : const [
                      'TravelBuddy',
                      'Favourites',
                      'Trip Planner',
                    ][_selectedTab],
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            Expanded(
              child: _showingSettings
                  ? SettingsPage(
                      settings: widget.settings,
                      onSettingsChanged: widget.onSettingsChanged,
                    )
                  : pages[_selectedTab],
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNavigation(
        selectedIndex: _selectedTab,
        onTap: _selectTab,
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.onMenuTap});
  final String title;
  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    color: travelCyan,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: [
        const Icon(Icons.explore_outlined, color: Colors.white, size: 25),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          onPressed: onMenuTap,
          tooltip: 'Open navigation menu',
          icon: const Icon(Icons.menu, color: Colors.white, size: 32),
        ),
      ],
    ),
  );
}

class _NavigationDrawer extends StatelessWidget {
  const _NavigationDrawer({
    required this.selectedTab,
    required this.showingSettings,
    required this.onSelectTab,
    required this.onOpenSettings,
  });
  final int selectedTab;
  final bool showingSettings;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final selectedColor = Theme.of(context).colorScheme.primary;
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              color: travelCyan,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.explore_outlined, color: Colors.white, size: 34),
                  SizedBox(height: 10),
                  Text(
                    'TravelBuddy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Plan your next place to explore',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _DrawerItem(
              icon: Icons.home_outlined,
              label: 'Home',
              selected: !showingSettings && selectedTab == 0,
              selectedColor: selectedColor,
              onTap: () => onSelectTab(0),
            ),
            _DrawerItem(
              icon: Icons.favorite_border,
              label: 'Favourites',
              selected: !showingSettings && selectedTab == 1,
              selectedColor: selectedColor,
              onTap: () => onSelectTab(1),
            ),
            _DrawerItem(
              icon: Icons.calendar_month_outlined,
              label: 'Trip Planner',
              selected: !showingSettings && selectedTab == 2,
              selectedColor: selectedColor,
              onTap: () => onSelectTab(2),
            ),
            const Divider(height: 32),
            _DrawerItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              selected: showingSettings,
              selectedColor: selectedColor,
              onTap: onOpenSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: selected ? selectedColor : null),
    title: Text(label),
    selected: selected,
    selectedTileColor: selectedColor.withValues(alpha: 0.12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    onTap: onTap,
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
  });
  final TravelBuddySettings settings;
  final ValueChanged<TravelBuddySettings> onSettingsChanged;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
    children: [
      Text(
        'Appearance',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),
      Text(
        'Choose the display that is most comfortable for you. Changes are saved on this device.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 20),
      Card(
        child: SwitchListTile(
          secondary: Icon(
            settings.darkMode
                ? Icons.dark_mode_outlined
                : Icons.light_mode_outlined,
          ),
          title: const Text('Dark mode'),
          subtitle: Text(
            settings.darkMode
                ? 'Dark appearance is on'
                : 'Light appearance is on',
          ),
          value: settings.darkMode,
          onChanged: (enabled) =>
              onSettingsChanged(settings.copyWith(darkMode: enabled)),
        ),
      ),
      const SizedBox(height: 18),
      Text(
        'Text size',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),
      Text(
        'This changes text throughout TravelBuddy.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      Card(
        child: RadioGroup<bool>(
          groupValue: settings.largeText,
          onChanged: (value) {
            if (value != null) {
              onSettingsChanged(settings.copyWith(largeText: value));
            }
          },
          child: const Column(
            children: [
              RadioListTile<bool>(
                title: Text('Normal'),
                subtitle: Text('Standard text size'),
                value: false,
              ),
              Divider(height: 1),
              RadioListTile<bool>(
                title: Text('Large'),
                subtitle: Text('Larger text for easier reading'),
                value: true,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({required this.selectedIndex, required this.onTap});
  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_rounded, 'Home'),
      (Icons.favorite_rounded, 'Favourites'),
      (Icons.calendar_month_rounded, 'Trip Planner'),
    ];
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: travelCyan,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      selectedLabelStyle: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 11),
      items: items
          .map(
            (item) =>
                BottomNavigationBarItem(icon: Icon(item.$1), label: item.$2),
          )
          .toList(),
    );
  }
}
