import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../features/activity/activity_status_widgets.dart';
import '../features/discovery/destination.dart';
import '../theme/travel_theme.dart';
import 'attraction_info_section.dart';
import 'review_widgets.dart';

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToTrip,
    required this.onTap,
  });
  final Destination destination;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToTrip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 2.25,
                child: DestinationPhoto(imageUrl: destination.imageUrl),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Theme.of(context).colorScheme.surface
                      .withValues(alpha: 0.94),
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: onToggleFavorite,
                    tooltip: isFavorite
                        ? 'Remove from favourites'
                        : 'Add to favourites',
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.redAccent : travelCyan,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  destination.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    AggregatedRatingText(
                      attractionName: destination.name,
                      fallbackRating: destination.rating,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Icon(Icons.star, color: Colors.amber, size: 17),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.location_on_outlined,
                      color: travelCyan,
                      size: 17,
                    ),
                    Flexible(
                      child: Text(
                        '${destination.distance} · ${destination.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ActivityStatusBadge(
                        attractionName: destination.name,
                        compact: true,
                      ),
                    ),
                    IconButton(
                      onPressed: onAddToTrip,
                      tooltip: 'Add to trip',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.calendar_month_outlined,
                        color: travelCyan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 18),
    child: Column(
      children: [
        Icon(
          icon,
          size: 48,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class DestinationPhoto extends StatelessWidget {
  const DestinationPhoto({super.key, required this.imageUrl});
  final String imageUrl;

  Widget _placeholder() => const ColoredBox(
    color: Color(0xFFD8EDF0),
    child: Center(
      child: Icon(
        Icons.photo_outlined,
        size: 36,
        color: travelCyan,
        semanticLabel: 'Photo unavailable',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) return _placeholder();
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (_, _) =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (_, _, _) => _placeholder(),
    );
  }
}

void showDestinationDetails(
  BuildContext context,
  Destination destination, {
  required VoidCallback onBackHome,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () {
                Navigator.pop(sheetContext);
                onBackHome();
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to homepage'),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: DestinationPhoto(imageUrl: destination.imageUrl),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              destination.name,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                AggregatedRatingText(
                  attractionName: destination.name,
                  fallbackRating: destination.rating,
                  showCount: true,
                  style: TextStyle(
                    color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                  ),
                ),
                const Icon(Icons.star, color: Colors.amber, size: 17),
                Flexible(
                  child: Text(
                    ' · ${destination.distance} · ${destination.location}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(sheetContext)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(destination.description),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openMap(
                  destination.location.isNotEmpty
                      ? destination.location
                      : '${destination.name}, Oshawa, Ontario',
                ),
                icon: const Icon(Icons.directions, color: Colors.white),
                label: const Text('Get Directions'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: travelCyan,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ActivityStatusPanel(attractionName: destination.name),
            const SizedBox(height: 18),
            AttractionInfoSection(
              attractionName: destination.name,
              location: destination.location,
              fallbackHours: destination.hours,
            ),
            const SizedBox(height: 22),
            ReviewsSection(
              attractionName: destination.name,
              fallbackRating: destination.rating,
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _openMap(String address) async {
  if (address.isEmpty || address == 'Unknown' || address == 'Attraction') {
    return;
  }
  final url = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
  );
  try {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  } catch (_) {}
}
