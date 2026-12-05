import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../features/discovery/destination.dart';

/// SQLite-backed history of the most recently opened attractions.
///
/// The table stores card data, rather than just a name, so an attraction can
/// be rendered from history after the app restarts.
class RecentlyViewedStore {
  RecentlyViewedStore._();

  static final RecentlyViewedStore instance = RecentlyViewedStore._();

  static const _databaseName = 'travelbuddy.db';
  static const _table = 'recently_viewed_attractions';
  static const _limit = 3;

  Future<Database>? _opening;

  Future<Database> get _db => _opening ??= _open();

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    return openDatabase(
      path.join(directory, _databaseName),
      version: 2,
      onCreate: (db, version) => _createTable(db),
      onUpgrade: (db, oldVersion, newVersion) async {
        // Recent history is disposable. Recreate it to remove the retired
        // activity-status field from databases created by version 1.
        await db.execute('DROP TABLE IF EXISTS $_table');
        await _createTable(db);
      },
    );
  }

  static Future<void> _createTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE $_table (
      name TEXT PRIMARY KEY,
      location TEXT NOT NULL,
      rating REAL NOT NULL,
      distance TEXT NOT NULL,
      description TEXT NOT NULL,
      image_url TEXT NOT NULL,
      hours TEXT NOT NULL,
      viewed_at INTEGER NOT NULL
    )
  ''');

  /// Saves [destination] as the newest item and retains only three unique
  /// attractions. Opening an existing attraction moves it back to the top.
  Future<void> record(Destination destination) async {
    final db = await _db;
    await db.transaction((transaction) async {
      await transaction.insert(_table, {
        'name': destination.name,
        'location': destination.location,
        'rating': destination.rating,
        'distance': destination.distance,
        'description': destination.description,
        'image_url': destination.imageUrl,
        'hours': destination.hours,
        'viewed_at': DateTime.now().microsecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await transaction.rawDelete('''
        DELETE FROM $_table
        WHERE name NOT IN (
          SELECT name FROM $_table ORDER BY viewed_at DESC LIMIT $_limit
        )
      ''');
    });
  }

  /// Reads the saved history newest first.
  Future<List<Destination>> load() async {
    final db = await _db;
    final rows = await db.query(
      _table,
      orderBy: 'viewed_at DESC',
      limit: _limit,
    );
    return rows
        .map(
          (row) => Destination(
            name: row['name']! as String,
            location: row['location']! as String,
            rating: (row['rating']! as num).toDouble(),
            distance: row['distance']! as String,
            description: row['description']! as String,
            imageUrl: row['image_url']! as String,
            hours: row['hours']! as String,
          ),
        )
        .toList(growable: false);
  }
}
