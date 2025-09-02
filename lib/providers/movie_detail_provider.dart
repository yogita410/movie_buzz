import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import '../models/response/movie.dart';
import '../repositories/movie_repository.dart';
import '../services/deep_link_service.dart';
import '../utils/resource.dart';

class MovieDetailProvider extends ChangeNotifier {
  final MovieRepository _movieRepository;

  MovieDetailProvider(this._movieRepository);

  Resource<Movie> _movie = const Loading();

  Resource<Movie> get movie => _movie;

  final DeepLinkService _deepLinkService = DeepLinkService();

  Future<void> loadMovieDetails(int movieId) async {
    try {
      _movie = const Loading();
      notifyListeners();

      final movieDetails = await _movieRepository.getMovieDetails(movieId);
      if (movieDetails != null) {
        _movie = Success(movieDetails);
      } else {
        _movie = const Error('Movie not found');
      }
    } catch (e) {
      _movie = Error('Failed to load movie details: ${e.toString()}');
    } finally {
      notifyListeners();
    }
  }

  Future<void> toggleBookmark() async {
    if (_movie is Success<Movie>) {
      final currentMovie = (_movie as Success<Movie>).data;

      try {
        if (currentMovie.isBookmarked) {
          await _movieRepository.removeBookmark(currentMovie.id);
        } else {
          await _movieRepository.bookmarkMovie(currentMovie.id);
        }

        // Update local state
        final updatedMovie =
            currentMovie.copyWith(isBookmarked: !currentMovie.isBookmarked);
        _movie = Success(updatedMovie);
        notifyListeners();
      } catch (e) {
        print('Error toggling bookmark: $e');
      }
    }
  }

  Future<void> shareMovie() async {
    if (_movie is Success<Movie>) {
      final currentMovie = (_movie as Success<Movie>).data;

      try {
        final shareText = _deepLinkService.generateShareText(currentMovie.id, currentMovie.title??"", currentMovie.overview??"", currentMovie.voteAverage);
        await Share.share(shareText);
      } catch (e) {
        print('Error sharing movie: $e');
      }
    }
  }
}
