class Destination {
  const Destination({
    required this.name,
    required this.location,
    required this.rating,
    required this.distance,
    required this.description,
    required this.imageUrl,
    this.activity = 'Quiet',
    this.hours = '9:00 AM - 10:00 PM',
  });

  final String name;
  final String location;
  final double rating;
  final String distance;
  final String description;
  final String imageUrl;
  final String activity;
  final String hours;
}

const sampleDestinations = <Destination>[
  Destination(
    name: 'Oshawa Museum',
    location: 'Lakeview Park, Oshawa',
    rating: 4.3,
    distance: '1.8 km',
    description: 'A historic site in Lakeview Park that tells the story of Oshawa through its local heritage.',
    imageUrl: '',
  ),
  Destination(
    name: 'Lakeview Park',
    location: 'Oshawa, Ontario',
    rating: 4.8,
    distance: '2.4 km',
    description: 'A relaxing waterfront park with walking paths, green spaces, and views of Lake Ontario.',
    imageUrl: '',
  ),
  Destination(
    name: 'Parkwood Estate',
    location: 'downtown Oshawa',
    rating: 4.6,
    distance: '3.1 km',
    description: 'Explore a historic estate with gardens, architecture, and seasonal tours.',
    imageUrl: '',
  ),
];
