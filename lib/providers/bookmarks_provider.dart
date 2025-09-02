import 'package:flutter/foundation.dart';
import '../models/response/movie.dart';
import '../repositories/movie_repository.dart';
import '../utils/resource.dart';

class BookmarksProvider extends ChangeNotifier {
  final MovieRepository _movieRepository;

  BookmarksProvider (this._movieRepository);

  Resource<List<Movie>> _bookmarkedMovies = const Loading();
  Resource<List<Movie>> get bookmarkedMovies => _bookmarkedMovies;

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  Future<void> loadBookmarkedMovies({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      _bookmarkedMovies = const Loading();
      notifyListeners();
    } else {
      _isRefreshing = true;
      notifyListeners();
    }

    try {
      final movies = await _movieRepository.getBookmarkedMovies();
      _bookmarkedMovies = Success(movies);
    } catch (e) {
      _bookmarkedMovies = Error('Failed to load bookmarked movies: ${e.toString()}');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> refreshBookmarks() async {
    await loadBookmarkedMovies(forceRefresh: true);
  }

  Future<void> removeBookmark(Movie movie) async {
    try {
      await _movieRepository.removeBookmark(movie.id);

      // Update local state by removing the movie from the list
      if (_bookmarkedMovies is Success<List<Movie>>) {
        final currentMovies = (_bookmarkedMovies as Success<List<Movie>>).data;
        final updatedMovies = currentMovies.where((m) => m.id != movie.id).toList();
        _bookmarkedMovies = Success(updatedMovies);
        notifyListeners();
      }
    } catch (e) {
      print('Error removing bookmark: $e');
    }
  }

  bool get hasBookmarks {
    if (_bookmarkedMovies is Success<List<Movie>>) {
      return (_bookmarkedMovies as Success<List<Movie>>).data.isNotEmpty;
    }
    return false;
  }
}