import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/response/movie.dart';
import '../repositories/movie_repository.dart';
import '../utils/resource.dart';

class SearchProvider extends ChangeNotifier {
  final MovieRepository _movieRepository;

  SearchProvider(this._movieRepository);

  Resource<List<Movie>> _searchResults = const Success([]);
  Resource<List<Movie>> get searchResults => _searchResults;

  String _currentQuery = '';
  String get currentQuery => _currentQuery;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  Timer? _debounceTimer;

  void searchMovies(String query) {
    _currentQuery = query;
    
    // Cancel previous timer
    _debounceTimer?.cancel();
    
    if (query.isEmpty) {
      _searchResults = const Success([]);
      notifyListeners();
      return;
    }

    // Show loading state immediately for better UX
    _isSearching = true;
    notifyListeners();

    // Set up debounce timer
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    try {
      _searchResults = const Loading();
      notifyListeners();

      final movies = await _movieRepository.searchMovies(query);
      _searchResults = Success(movies);
    } catch (e) {
      _searchResults = Error('Search failed: ${e.toString()}');
    } finally {
      _isSearching = false;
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
      if (_searchResults is Success<List<Movie>>) {
        final moviesList = (_searchResults as Success<List<Movie>>).data;
        final updatedMovies = moviesList.map((m) {
          if (m.id == movie.id) {
            return m.copyWith(isBookmarked: !movie.isBookmarked);
          }
          return m;
        }).toList();
        _searchResults = Success(updatedMovies);
        notifyListeners();
      }
    } catch (e) {
      print('Error toggling bookmark: $e');
    }
  }

  void clearSearch() {
    _currentQuery = '';
    _searchResults = const Success([]);
    _debounceTimer?.cancel();
    _isSearching = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}