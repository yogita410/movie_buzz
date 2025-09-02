import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/response/movie.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'movie_buzz.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movies(
        id INTEGER PRIMARY KEY,
        title TEXT,
        overview TEXT,
        poster_path TEXT,
        backdrop_path TEXT,
        release_date TEXT ,
        vote_average REAL NOT NULL,
        vote_count INTEGER NOT NULL,
        genre_ids TEXT NOT NULL,
        original_title TEXT,
        original_language TEXT,
        adult INTEGER NOT NULL DEFAULT 0,
        popularity REAL NOT NULL DEFAULT 0.0,
        video INTEGER NOT NULL DEFAULT 0,
        tagline TEXT,
        runtime INTEGER,
        is_bookmarked INTEGER NOT NULL DEFAULT 0,
        is_trending INTEGER NOT NULL DEFAULT 0,
        is_trending_day INTEGER NOT NULL DEFAULT 0,
        is_trending_week INTEGER NOT NULL DEFAULT 0,
        is_now_playing INTEGER NOT NULL DEFAULT 0,
        last_updated INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks(
        id INTEGER PRIMARY KEY,
        movie_id INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (movie_id) REFERENCES movies (id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE movies ADD COLUMN is_trending_day INTEGER NOT NULL DEFAULT 0');
      await db.execute('ALTER TABLE movies ADD COLUMN is_trending_week INTEGER NOT NULL DEFAULT 0');
    }
  }

  Future<int> insertMovie(Movie movie, {bool isTrending = false, bool isTrendingDay = false, bool isTrendingWeek = false, bool isNowPlaying = false}) async {
    final db = await database;
    final movieMap = movie.toDbMap();
    movieMap['is_trending'] = isTrending ? 1 : 0;
    movieMap['is_trending_day'] = isTrendingDay ? 1 : 0;
    movieMap['is_trending_week'] = isTrendingWeek ? 1 : 0;
    movieMap['is_now_playing'] = isNowPlaying ? 1 : 0;
    movieMap['last_updated'] = DateTime.now().millisecondsSinceEpoch;
    
    return await db.insert(
      'movies',
      movieMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> insertMovies(List<Movie> movies, {bool isTrending = false, bool isTrendingDay = false, bool isTrendingWeek = false, bool isNowPlaying = false}) async {
    final db = await database;
    final batch = db.batch();
    
    for (final movie in movies) {
      final movieMap = movie.toDbMap();
      movieMap['is_trending'] = isTrending ? 1 : 0;
      movieMap['is_trending_day'] = isTrendingDay ? 1 : 0;
      movieMap['is_trending_week'] = isTrendingWeek ? 1 : 0;
      movieMap['is_now_playing'] = isNowPlaying ? 1 : 0;
      movieMap['last_updated'] = DateTime.now().millisecondsSinceEpoch;
      
      batch.insert(
        'movies',
        movieMap,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    
    final results = await batch.commit();
    return results.length;
  }

  Future<List<Movie>> getTrendingMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'is_trending = ? OR is_trending_day = ? OR is_trending_week = ?',
      whereArgs: [1, 1, 1],
      orderBy: 'last_updated DESC',
    );

    return List.generate(maps.length, (i) => Movie.fromDbMap(maps[i]));
  }

  Future<List<Movie>> getTrendingDayMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'is_trending_day = ?',
      whereArgs: [1],
      orderBy: 'last_updated DESC',
    );
    print(maps.toString());
    return List.generate(maps.length, (i) => Movie.fromDbMap(maps[i]));
  }

  Future<List<Movie>> getTrendingWeekMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'is_trending_week = ?',
      whereArgs: [1],
      orderBy: 'last_updated DESC',
    );

    return List.generate(maps.length, (i) => Movie.fromDbMap(maps[i]));
  }

  Future<List<Movie>> getNowPlayingMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'is_now_playing = ?',
      whereArgs: [1],
      orderBy: 'last_updated DESC',
    );

    return List.generate(maps.length, (i) => Movie.fromDbMap(maps[i]));
  }

  Future<Movie?> getMovie(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Movie.fromDbMap(maps.first);
    }
    return null;
  }

  Future<List<Movie>> searchMovies(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'title LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'vote_average DESC',
    );

    return List.generate(maps.length, (i) => Movie.fromDbMap(maps[i]));
  }

  Future<int> bookmarkMovie(int movieId) async {
    final db = await database;
    
    await db.update(
      'movies',
      {'is_bookmarked': 1},
      where: 'id = ?',
      whereArgs: [movieId],
    );
    
    return await db.insert(
      'bookmarks',
      {
        'movie_id': movieId,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> removeBookmark(int movieId) async {
    final db = await database;
    
    await db.update(
      'movies',
      {'is_bookmarked': 0},
      where: 'id = ?',
      whereArgs: [movieId],
    );
    
    return await db.delete(
      'bookmarks',
      where: 'movie_id = ?',
      whereArgs: [movieId],
    );
  }

  Future<List<Movie>> getBookmarkedMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT m.* FROM movies m
      INNER JOIN bookmarks b ON m.id = b.movie_id
      ORDER BY b.created_at DESC
    ''');

    return List.generate(maps.length, (i) => Movie.fromDbMap(maps[i]));
  }

  Future<bool> isMovieBookmarked(int movieId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'bookmarks',
      where: 'movie_id = ?',
      whereArgs: [movieId],
    );

    return maps.isNotEmpty;
  }

  Future<void> clearCache({bool keepBookmarks = true}) async {
    final db = await database;
    
    if (keepBookmarks) {
      await db.delete('movies', where: 'is_bookmarked = 0');
    } else {
      await db.delete('movies');
      await db.delete('bookmarks');
    }
  }

  Future<void> clearTrendingDayCache() async {
    final db = await database;
    await db.update(
      'movies',
      {'is_trending_day': 0},
      where: 'is_trending_day = ? AND is_bookmarked = ?',
      whereArgs: [1, 0],
    );
  }

  Future<void> clearTrendingWeekCache() async {
    final db = await database;
    await db.update(
      'movies',
      {'is_trending_week': 0},
      where: 'is_trending_week = ? AND is_bookmarked = ?',
      whereArgs: [1, 0],
    );
  }

  Future<bool> isCacheExpired({int maxAgeHours = 24}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      columns: ['MAX(last_updated) as last_updated'],
    );

    if (maps.isEmpty || maps.first['last_updated'] == null) {
      return true;
    }

    final lastUpdated = DateTime.fromMillisecondsSinceEpoch(maps.first['last_updated']);
    final now = DateTime.now();
    final difference = now.difference(lastUpdated);

    return difference.inHours >= maxAgeHours;
  }
}