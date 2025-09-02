import 'package:flutter/foundation.dart';
import '../models/response/movie.dart';
import '../repositories/movie_repository.dart';
import '../utils/resource.dart';

class HomeProvider extends ChangeNotifier {
  final MovieRepository _movieRepository;

  HomeProvider(this._movieRepository);

  // Trending Movies State
  Resource<List<Movie>> _trendingMovies = const Loading();
  Resource<List<Movie>> get trendingMovies => _trendingMovies;
  int _trendingCurrentPage = 1;
  int get trendingCurrentPage => _trendingCurrentPage;
  bool _trendingHasMorePages = true;
  bool get trendingHasMorePages => _trendingHasMorePages;
  bool _isLoadingMoreTrending = false;
  bool get isLoadingMoreTrending => _isLoadingMoreTrending;

  // Now Playing Movies State
  Resource<List<Movie>> _nowPlayingMovies = const Loading();
  Resource<List<Movie>> get nowPlayingMovies => _nowPlayingMovies;
  int _nowPlayingCurrentPage = 1;
  int get nowPlayingCurrentPage => _nowPlayingCurrentPage;
  bool _nowPlayingHasMorePages = true;
  bool get nowPlayingHasMorePages => _nowPlayingHasMorePages;
  bool _isLoadingMoreNowPlaying = false;
  bool get isLoadingMoreNowPlaying => _isLoadingMoreNowPlaying;

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  Future<void> loadMovies({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      _trendingMovies = const Loading();
      _nowPlayingMovies = const Loading();
      _resetPagination();
      notifyListeners();
    } else {
      _isRefreshing = true;
      notifyListeners();
    }

    try {
      // Load both trending and now playing movies concurrently
      final results = await Future.wait([
        _movieRepository.getTrendingMovies(page: 1, forceRefresh: forceRefresh),
        _movieRepository.getNowPlayingMovies(page: 1, forceRefresh: forceRefresh),
      ]);

      _trendingMovies = Success(results[0]);
      _nowPlayingMovies = Success(results[1]);
      _trendingCurrentPage = 1;
      _nowPlayingCurrentPage = 1;
      _trendingHasMorePages = results[0].length >= 20;
      _nowPlayingHasMorePages = results[1].length >= 20;
    } catch (e) {
      _trendingMovies = Error('Failed to load trending movies: ${e.toString()}');
      _nowPlayingMovies = Error('Failed to load now playing movies: ${e.toString()}');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void _resetPagination() {
    _trendingCurrentPage = 1;
    _nowPlayingCurrentPage = 1;
    _trendingHasMorePages = true;
    _nowPlayingHasMorePages = true;
    _isLoadingMoreTrending = false;
    _isLoadingMoreNowPlaying = false;
  }

  Future<void> refreshMovies() async {
    await loadMovies(forceRefresh: true);
  }

  Future<void> loadMoreTrendingMovies() async {
    if (_isLoadingMoreTrending || !_trendingHasMorePages || _trendingMovies is! Success<List<Movie>>) return;

    _isLoadingMoreTrending = true;
    notifyListeners();

    try {
      final nextPage = _trendingCurrentPage + 1;
      final newMovies = await _movieRepository.getTrendingMovies(page: nextPage);
      
      if (newMovies.isNotEmpty) {
        final currentMovies = (_trendingMovies as Success<List<Movie>>).data;
        final allMovies = [...currentMovies, ...newMovies];
        _trendingMovies = Success(allMovies);
        _trendingCurrentPage = nextPage;
        _trendingHasMorePages = newMovies.length >= 20;
      } else {
        _trendingHasMorePages = false;
      }
    } catch (e) {
      debugPrint('Error loading more trending movies: $e');
    } finally {
      _isLoadingMoreTrending = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreNowPlayingMovies() async {
    if (_isLoadingMoreNowPlaying || !_nowPlayingHasMorePages || _nowPlayingMovies is! Success<List<Movie>>) return;

    _isLoadingMoreNowPlaying = true;
    notifyListeners();

    try {
      final nextPage = _nowPlayingCurrentPage + 1;
      final newMovies = await _movieRepository.getNowPlayingMovies(page: nextPage);
      
      if (newMovies.isNotEmpty) {
        final currentMovies = (_nowPlayingMovies as Success<List<Movie>>).data;
        final allMovies = [...currentMovies, ...newMovies];
        _nowPlayingMovies = Success(allMovies);
        _nowPlayingCurrentPage = nextPage;
        _nowPlayingHasMorePages = newMovies.length >= 20;
      } else {
        _nowPlayingHasMorePages = false;
      }
    } catch (e) {
      debugPrint('Error loading more now playing movies: $e');
    } finally {
      _isLoadingMoreNowPlaying = false;
      notifyListeners();
    }
  }

  Future<void> toggleBookmark(Movie movie) async {
    try {
      if (movie.isBookmarked) {
        await _movieRepository.removeBookmark(movie.id);
      } else {
        await _movieRepository.bookmarkMovie(movie.id);
      }

      // Update local state
      _updateMovieBookmarkStatus(movie.id, !movie.isBookmarked);
      notifyListeners();
    } catch (e) {
      // Handle error - could show snackbar
      debugPrint('Error toggling bookmark: $e');
    }
  }

  void _updateMovieBookmarkStatus(int movieId, bool isBookmarked) {
    // Update trending movies
    if (_trendingMovies is Success<List<Movie>>) {
      final trendingList = (_trendingMovies as Success<List<Movie>>).data;
      final updatedTrending = trendingList.map((movie) {
        if (movie.id == movieId) {
          return movie.copyWith(isBookmarked: isBookmarked);
        }
        return movie;
      }).toList();
      _trendingMovies = Success(updatedTrending);
    }

    // Update now playing movies
    if (_nowPlayingMovies is Success<List<Movie>>) {
      final nowPlayingList = (_nowPlayingMovies as Success<List<Movie>>).data;
      final updatedNowPlaying = nowPlayingList.map((movie) {
        if (movie.id == movieId) {
          return movie.copyWith(isBookmarked: isBookmarked);
        }
        return movie;
      }).toList();
      _nowPlayingMovies = Success(updatedNowPlaying);
    }
  }
}