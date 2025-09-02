import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/response/movie_response.dart';
import '../models/response/movie.dart';
import '../constants/api_constants.dart';

part "movie_api_service.g.dart";

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class MovieApiService {
  factory MovieApiService(Dio dio, {String baseUrl}) = _MovieApiService;

  @GET(ApiConstants.trendingMoviesDay)
  Future<MovieResponse> getTrendingMoviesDay(
    @Query("language") String language,
    @Query("page") int page,
  );

  @GET(ApiConstants.trendingMoviesWeek)
  Future<MovieResponse> getTrendingMoviesWeek(
    @Query("language") String language,
    @Query("page") int page,
  );

  @GET(ApiConstants.nowPlayingMovies)
  Future<MovieResponse> getNowPlayingMovies(
    @Query("language") String language,
    @Query("page") int page,
  );

  @GET(ApiConstants.searchMovies)
  Future<MovieResponse> searchMovies(
    @Query("query") String query,
    @Query("language") String language,
    @Query("page") int page,
  );

  @GET("${ApiConstants.movieDetails}/{movie_id}")
  Future<Movie> getMovieDetails(
    @Path("movie_id") int movieId,
    @Query("language") String language,
  );
}