import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../models/response/movie.dart';
import '../services/movie_api_service.dart';
import '../services/database_service.dart';

abstract class MovieRepository {
  Future<List<Movie>> getTrendingMovies({int page = 1, bool forceRefresh = false});
  Future<List<Movie>> getTrendingMoviesDay({int page = 1, bool forceRefresh = false});
  Future<List<Movie>> getTrendingMoviesWeek({int page = 1, bool forceRefresh = false});
  Future<List<Movie>> getNowPlayingMovies({int page = 1, bool forceRefresh = false});
  Future<List<Movie>> searchMovies(String query, {int page = 1});
  Future<Movie?> getMovieDetails(int movieId);
  Future<bool> bookmarkMovie(int movieId);
  Future<bool> removeBookmark(int movieId);
  Future<List<Movie>> getBookmarkedMovies();
  Future<bool> isMovieBookmarked(int movieId);
}

class MovieRepositoryImpl implements MovieRepository {
  final MovieApiService _apiService;
  final DatabaseService _databaseService;
  final Connectivity _connectivity;

  MovieRepositoryImpl(
    this._apiService,
    this._databaseService,
    this._connectivity,
  );

  Future<bool> _isConnected() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  @override
  Future<List<Movie>> getTrendingMovies({int page = 1, bool forceRefresh = false}) async {
    try {
      final isConnected = await _isConnected();
      final isCacheExpired = await _databaseService.isCacheExpired();
      
      if (isConnected && (forceRefresh || isCacheExpired || page > 1)) {
        final response = await _apiService.getTrendingMoviesDay(
          'en-US',
          page,
        );
        
        if (page == 1 && (forceRefresh || isCacheExpired)) {

         await _databaseService.clearCache(keepBookmarks: true);
        }

        // Update bookmark status for movies from API
        final moviesWithBookmarks = <Movie>[];
        for (final movie in response.results) {
          final isBookmarked = await _databaseService.isMovieBookmarked(movie.id);
          moviesWithBookmarks.add(movie.copyWith(isBookmarked: isBookmarked));
        }

        // Store all paginated data in database for offline access
        await _databaseService.insertMovies(
          moviesWithBookmarks,
          isTrending: true,
          isTrendingDay: true,
        );
        
        return moviesWithBookmarks;
      } else {
        // Return from local database
        return await _databaseService.getTrendingMovies();
      }
    } catch (e) {
      debugPrint('Error fetching trending movies: $e');
      return await _databaseService.getTrendingMovies();
    }
  }

  @override
  Future<List<Movie>> getTrendingMoviesDay({int page = 1, bool forceRefresh = false}) async {
    try {
      final isConnected = await _isConnected();
      final isCacheExpired = await _databaseService.isCacheExpired();
      
      if (isConnected && (forceRefresh || isCacheExpired || page > 1)) {
        final response = await _apiService.getTrendingMoviesDay(
          'en-US',
          page,
        );
        
        if (page == 1 && (forceRefresh || isCacheExpired)) {
          await _databaseService.clearTrendingDayCache();
        }

        // Update bookmark status for movies from API
        final moviesWithBookmarks = <Movie>[];
        for (final movie in response.results) {
          final isBookmarked = await _databaseService.isMovieBookmarked(movie.id);
          moviesWithBookmarks.add(movie.copyWith(isBookmarked: isBookmarked));
        }

        // Store with trending day flag
        await _databaseService.insertMovies(
          moviesWithBookmarks,
          isTrendingDay: true,
        );
        
        return moviesWithBookmarks;
      } else {
        // Return from local database
        return await _databaseService.getTrendingDayMovies();
      }
    } catch (e) {
      debugPrint('Error fetching trending day movies: $e');
      return await _databaseService.getTrendingDayMovies();
    }
  }

  @override
  Future<List<Movie>> getTrendingMoviesWeek({int page = 1, bool forceRefresh = false}) async {
    try {
      final isConnected = await _isConnected();
      final isCacheExpired = await _databaseService.isCacheExpired();
      
      if (isConnected && (forceRefresh || isCacheExpired || page > 1)) {
        final response = await _apiService.getTrendingMoviesWeek(
          'en-US',
          page,
        );
        
        if (page == 1 && (forceRefresh || isCacheExpired)) {
          await _databaseService.clearTrendingWeekCache();
        }
        
        // Update bookmark status for movies from API
        final moviesWithBookmarks = <Movie>[];
        for (final movie in response.results) {
          final isBookmarked = await _databaseService.isMovieBookmarked(movie.id);
          moviesWithBookmarks.add(movie.copyWith(isBookmarked: isBookmarked));
        }
        
        // Store with trending week flag
        await _databaseService.insertMovies(
          moviesWithBookmarks,
          isTrendingWeek: true,
        );
        
        return moviesWithBookmarks;
      } else {
        // Return from local database
        return await _databaseService.getTrendingWeekMovies();
      }
    } catch (e) {
      debugPrint('Error fetching trending week movies: $e');
      return await _databaseService.getTrendingWeekMovies();
    }
  }

  @override
  Future<List<Movie>> getNowPlayingMovies({int page = 1, bool forceRefresh = false}) async {
    try {
      final isConnected = await _isConnected();
      final isCacheExpired = await _databaseService.isCacheExpired();
      
      if (isConnected && (forceRefresh || isCacheExpired || page > 1)) {
        final response = await _apiService.getNowPlayingMovies(
          'en-US',
          page,
        );
        
        // Update bookmark status for movies from API
        final moviesWithBookmarks = <Movie>[];
        for (final movie in response.results) {
          final isBookmarked = await _databaseService.isMovieBookmarked(movie.id);
          moviesWithBookmarks.add(movie.copyWith(isBookmarked: isBookmarked));
        }
        
        // Store all paginated data in database for offline access
        await _databaseService.insertMovies(
          moviesWithBookmarks,
          isNowPlaying: true,
        );
        
        return moviesWithBookmarks;
      } else {
        // Return from local database
        return await _databaseService.getNowPlayingMovies();
      }
    } catch (e) {
      debugPrint('Error fetching now playing movies: $e');
      // Fallback to local data
      return await _databaseService.getNowPlayingMovies();
    }
  }

  @override
  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final isConnected = await _isConnected();
      
      if (isConnected) {
        final response = await _apiService.searchMovies(
          query,
          'en-US',
          page,
        );
        
        // Update bookmark status for search results
        final moviesWithBookmarks = <Movie>[];
        for (final movie in response.results) {
          final isBookmarked = await _databaseService.isMovieBookmarked(movie.id);
          moviesWithBookmarks.add(movie.copyWith(isBookmarked: isBookmarked));
        }
        
        // Store search results in database for offline access
        await _databaseService.insertMovies(moviesWithBookmarks);
        
        return moviesWithBookmarks;
      } else {
        // Search in local database when offline
        return await _databaseService.searchMovies(query);
      }
    } catch (e) {
      debugPrint('Error searching movies: $e');
      // Fallback to local search
      return await _databaseService.searchMovies(query);
    }
  }

  @override
  Future<Movie?> getMovieDetails(int movieId) async {
    try {
      final isConnected = await _isConnected();
      
      if (isConnected) {
        final movie = await _apiService.getMovieDetails(movieId, 'en-US');
        final isBookmarked = await _databaseService.isMovieBookmarked(movieId);
        final movieWithBookmark = movie.copyWith(isBookmarked: isBookmarked);
        
        // Store movie details in database
        await _databaseService.insertMovie(movieWithBookmark);
        
        return movieWithBookmark;
      } else {
        // Return from local database
        final movie = await _databaseService.getMovie(movieId);
        return movie;
      }
    } catch (e) {
      debugPrint('Error fetching movie details: $e');
      // Fallback to local data
      return await _databaseService.getMovie(movieId);
    }
  }

  @override
  Future<bool> bookmarkMovie(int movieId) async {
    try {
      await _databaseService.bookmarkMovie(movieId);
      return true;
    } catch (e) {
      debugPrint('Error bookmarking movie: $e');
      return false;
    }
  }

  @override
  Future<bool> removeBookmark(int movieId) async {
    try {
      await _databaseService.removeBookmark(movieId);
      return true;
    } catch (e) {
      debugPrint('Error removing bookmark: $e');
      return false;
    }
  }

  @override
  Future<List<Movie>> getBookmarkedMovies() async {
    try {
      return await _databaseService.getBookmarkedMovies();
    } catch (e) {
      debugPrint('Error fetching bookmarked movies: $e');
      return [];
    }
  }

  @override
  Future<bool> isMovieBookmarked(int movieId) async {
    try {
      return await _databaseService.isMovieBookmarked(movieId);
    } catch (e) {
      debugPrint('Error checking bookmark status: $e');
      return false;
    }
  }
}