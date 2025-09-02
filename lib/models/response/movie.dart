
import 'package:json_annotation/json_annotation.dart';

part 'movie.g.dart';

@JsonSerializable()
class Movie {
  final int id;
  final String title;
  final String overview;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  @JsonKey(name: 'release_date')
  final String releaseDate;
  @JsonKey(name: 'vote_average')
  final double voteAverage;
  @JsonKey(name: 'vote_count')
  final int voteCount;
  @JsonKey(name: 'genre_ids')
  final List<int> genreIds;
  @JsonKey(name: 'original_title')
  final String? originalTitle;
  @JsonKey(name: 'original_language')
  final String? originalLanguage;
  final bool adult;
  final double popularity;
  final bool video;
  final String? tagline;
  final int? runtime;
  final bool isBookmarked;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
    required this.genreIds,
    this.originalTitle,
    this.originalLanguage,
    required this.adult,
    required this.popularity,
    required this.video,
    this.tagline,
    this.runtime,
    this.isBookmarked = false,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => _$MovieFromJson(json);
  Map<String, dynamic> toJson() => _$MovieToJson(this);

  Movie copyWith({
    int? id,
    String? title,
    String? overview,
    String? posterPath,
    String? backdropPath,
    String? releaseDate,
    double? voteAverage,
    int? voteCount,
    List<int>? genreIds,
    String? originalTitle,
    String? originalLanguage,
    bool? adult,
    double? popularity,
    bool? video,
    String? tagline,
    int? runtime,
    bool? isBookmarked,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      releaseDate: releaseDate ?? this.releaseDate,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      genreIds: genreIds ?? this.genreIds,
      originalTitle: originalTitle ?? this.originalTitle,
      originalLanguage: originalLanguage ?? this.originalLanguage,
      adult: adult ?? this.adult,
      popularity: popularity ?? this.popularity,
      video: video ?? this.video,
      tagline: tagline ?? this.tagline,
      runtime: runtime ?? this.runtime,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'release_date': releaseDate,
      'vote_average': voteAverage,
      'vote_count': voteCount,
      'genre_ids': genreIds.join(','),
      'original_title': originalTitle,
      'original_language': originalLanguage,
      'adult': adult ? 1 : 0,
      'popularity': popularity,
      'video': video ? 1 : 0,
      'tagline': tagline,
      'runtime': runtime,
      'is_bookmarked': isBookmarked ? 1 : 0,
    };
  }

  factory Movie.fromDbMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'],
      title: map['title'],
      overview: map['overview'],
      posterPath: map['poster_path'],
      backdropPath: map['backdrop_path'],
      releaseDate: map['release_date'],
      voteAverage: map['vote_average'].toDouble(),
      voteCount: map['vote_count'],
      genreIds: map['genre_ids'].split(',').map<int>((e) => int.parse(e)).toList(),
      originalTitle: map['original_title'],
      originalLanguage: map['original_language'],
      adult: map['adult'] == 1,
      popularity: map['popularity'].toDouble(),
      video: map['video'] == 1,
      tagline: map['tagline'],
      runtime: map['runtime'],
      isBookmarked: map['is_bookmarked'] == 1,
    );
  }
}