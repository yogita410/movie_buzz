import 'package:flutter/foundation.dart';
import '../models/response/movie.dart';
import '../repositories/movie_repository.dart';
import '../utils/resource.dart';

class HomeProvider extends ChangeNotifier {
  final MovieRepository _movieRepository;

  HomeProvider(this._movieRepository);

  // Tab State
  int _selectedTrendingTab = 0; // 0 for day, 1 for week
  int get selectedTrendingTab => _selectedTrendingTab;

  // Trending Day Movies State
  Resource<List<Movie>> _trendingDayMovies = const Loading();
  Resource<List<Movie>> get trendingDayMovies => _trendingDayMovies;
  int _trendingDayCurrentPage = 1;
  int get trendingDayCurrentPage => _trendingDayCurrentPage;
  bool _trendingDayHasMorePages = true;
  bool get trendingDayHasMorePages => _trendingDayHasMorePages;
  bool _isLoadingMoreTrendingDay = false;
  bool get isLoadingMoreTrendingDay => _isLoadingMoreTrendingDay;

  // Trending Week Movies State
  Resource<List<Movie>> _trendingWeekMovies = const Loading();
  Resource<List<Movie>> get trendingWeekMovies => _trendingWeekMovies;
  int _trendingWeekCurrentPage = 1;
  int get trendingWeekCurrentPage => _trendingWeekCurrentPage;
  bool _trendingWeekHasMorePages = true;
  bool get trendingWeekHasMorePages => _trendingWeekHasMorePages;
  bool _isLoadingMoreTrendingWeek = false;
  bool get isLoadingMoreTrendingWeek => _isLoadingMoreTrendingWeek;

  // Legacy getter for backward compatibility
  Resource<List<Movie>> get trendingMovies => _selectedTrendingTab == 0 ? _trendingDayMovies : _trendingWeekMovies;
  bool get trendingHasMorePages => _selectedTrendingTab == 0 ? _trendingDayHasMorePages : _trendingWeekHasMorePages;
  bool get isLoadingMoreTrending => _selectedTrendingTab == 0 ? _isLoadingMoreTrendingDay : _isLoadingMoreTrendingWeek;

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

  void switchTrendingTab(int tabIndex) {
    if (_selectedTrendingTab != tabIndex) {
      _selectedTrendingTab = tabIndex;
      notifyListeners();
      
      // Load data for the selected tab if not already loaded
      if (tabIndex == 0 && _trendingDayMovies is Loading) {
        _loadTrendingDayMovies();
      } else if (tabIndex == 1 && _trendingWeekMovies is Loading) {
        _loadTrendingWeekMovies();
      }
    }
  }

  Future<void> loadMovies({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      _trendingDayMovies = const Loading();
      _trendingWeekMovies = const Loading();
      _nowPlayingMovies = const Loading();
      _resetPagination();
      notifyListeners();
    } else {
      _isRefreshing = true;
      notifyListeners();
    }

    try {
      // Load trending day, trending week, and now playing movies concurrently
      final results = await Future.wait([
        _movieRepository.getTrendingMoviesDay(page: 1, forceRefresh: forceRefresh),
        _movieRepository.getTrendingMoviesWeek(page: 1, forceRefresh: forceRefresh),
        _movieRepository.getNowPlayingMovies(page: 1, forceRefresh: forceRefresh),
      ]);

      _trendingDayMovies = Success(results[0]);
      _trendingWeekMovies = Success(results[1]);
      _nowPlayingMovies = Success(results[2]);
      _trendingDayCurrentPage = 1;
      _trendingWeekCurrentPage = 1;
      _nowPlayingCurrentPage = 1;
      _trendingDayHasMorePages = results[0].length >= 20;
      _trendingWeekHasMorePages = results[1].length >= 20;
      _nowPlayingHasMorePages = results[2].length >= 20;
    } catch (e) {
      _trendingDayMovies = Error('Failed to load trending day movies: ${e.toString()}');
      _trendingWeekMovies = Error('Failed to load trending week movies: ${e.toString()}');
      _nowPlayingMovies = Error('Failed to load now playing movies: ${e.toString()}');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> _loadTrendingDayMovies({bool forceRefresh = false}) async {
    try {
      final movies = await _movieRepository.getTrendingMoviesDay(page: 1, forceRefresh: forceRefresh);
      _trendingDayMovies = Success(movies);
      _trendingDayCurrentPage = 1;
      _trendingDayHasMorePages = movies.length >= 20;
    } catch (e) {
      _trendingDayMovies = Error('Failed to load trending day movies: ${e.toString()}');
    }
    notifyListeners();
  }

  Future<void> _loadTrendingWeekMovies({bool forceRefresh = false}) async {
    try {
      final movies = await _movieRepository.getTrendingMoviesWeek(page: 1, forceRefresh: forceRefresh);
      _trendingWeekMovies = Success(movies);
      _trendingWeekCurrentPage = 1;
      _trendingWeekHasMorePages = movies.length >= 20;
    } catch (e) {
      _trendingWeekMovies = Error('Failed to load trending week movies: ${e.toString()}');
    }
    notifyListeners();
  }

  void _resetPagination() {
    _trendingDayCurrentPage = 1;
    _trendingWeekCurrentPage = 1;
    _nowPlayingCurrentPage = 1;
    _trendingDayHasMorePages = true;
    _trendingWeekHasMorePages = true;
    _nowPlayingHasMorePages = true;
    _isLoadingMoreTrendingDay = false;
    _isLoadingMoreTrendingWeek = false;
    _isLoadingMoreNowPlaying = false;
  }

  Future<void> refreshMovies() async {
    await loadMovies(forceRefresh: true);
  }

  Future<void> loadMoreTrendingMovies() async {
    if (_selectedTrendingTab == 0) {
      await loadMoreTrendingDayMovies();
    } else {
      await loadMoreTrendingWeekMovies();
    }
  }

  Future<void> loadMoreTrendingDayMovies() async {
    if (_isLoadingMoreTrendingDay || !_trendingDayHasMorePages || _trendingDayMovies is! Success<List<Movie>>) return;

    _isLoadingMoreTrendingDay = true;
    notifyListeners();

    try {
      final nextPage = _trendingDayCurrentPage + 1;
      final newMovies = await _movieRepository.getTrendingMoviesDay(page: nextPage);
      
      if (newMovies.isNotEmpty) {
        final currentMovies = (_trendingDayMovies as Success<List<Movie>>).data;
        final allMovies = [...currentMovies, ...newMovies];
        _trendingDayMovies = Success(allMovies);
        _trendingDayCurrentPage = nextPage;
        _trendingDayHasMorePages = newMovies.length >= 20;
      } else {
        _trendingDayHasMorePages = false;
      }
    } catch (e) {
      debugPrint('Error loading more trending day movies: $e');
    } finally {
      _isLoadingMoreTrendingDay = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreTrendingWeekMovies() async {
    if (_isLoadingMoreTrendingWeek || !_trendingWeekHasMorePages || _trendingWeekMovies is! Success<List<Movie>>) return;

    _isLoadingMoreTrendingWeek = true;
    notifyListeners();

    try {
      final nextPage = _trendingWeekCurrentPage + 1;
      final newMovies = await _movieRepository.getTrendingMoviesWeek(page: nextPage);
      
      if (newMovies.isNotEmpty) {
        final currentMovies = (_trendingWeekMovies as Success<List<Movie>>).data;
        final allMovies = [...currentMovies, ...newMovies];
        _trendingWeekMovies = Success(allMovies);
        _trendingWeekCurrentPage = nextPage;
        _trendingWeekHasMorePages = newMovies.length >= 20;
      } else {
        _trendingWeekHasMorePages = false;
      }
    } catch (e) {
      debugPrint('Error loading more trending week movies: $e');
    } finally {
      _isLoadingMoreTrendingWeek = false;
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
    // Update trending day movies
    if (_trendingDayMovies is Success<List<Movie>>) {
      final trendingDayList = (_trendingDayMovies as Success<List<Movie>>).data;
      final updatedTrendingDay = trendingDayList.map((movie) {
        if (movie.id == movieId) {
          return movie.copyWith(isBookmarked: isBookmarked);
        }
        return movie;
      }).toList();
      _trendingDayMovies = Success(updatedTrendingDay);
    }

    // Update trending week movies
    if (_trendingWeekMovies is Success<List<Movie>>) {
      final trendingWeekList = (_trendingWeekMovies as Success<List<Movie>>).data;
      final updatedTrendingWeek = trendingWeekList.map((movie) {
        if (movie.id == movieId) {
          return movie.copyWith(isBookmarked: isBookmarked);
        }
        return movie;
      }).toList();
      _trendingWeekMovies = Success(updatedTrendingWeek);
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