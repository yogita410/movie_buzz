// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************


Movie _$MovieFromJson(Map<String, dynamic> json) => Movie(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      overview: json['overview'] as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: json['release_date'] as String,
      voteAverage: (json['vote_average'] as num).toDouble(),
      voteCount: (json['vote_count'] as num).toInt(),
      genreIds: (json['genre_ids'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      originalTitle: json['original_title'] as String?,
      originalLanguage: json['original_language'] as String?,
      adult: json['adult'] as bool,
      popularity: (json['popularity'] as num).toDouble(),
      video: json['video'] as bool,
      tagline: json['tagline'] as String?,
      runtime: (json['runtime'] as num?)?.toInt(),
      isBookmarked: json['isBookmarked'] as bool? ?? false,
    );

Map<String, dynamic> _$MovieToJson(Movie instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'overview': instance.overview,
      'poster_path': instance.posterPath,
      'backdrop_path': instance.backdropPath,
      'release_date': instance.releaseDate,
      'vote_average': instance.voteAverage,
      'vote_count': instance.voteCount,
      'genre_ids': instance.genreIds,
      'original_title': instance.originalTitle,
      'original_language': instance.originalLanguage,
      'adult': instance.adult,
      'popularity': instance.popularity,
      'video': instance.video,
      'tagline': instance.tagline,
      'runtime': instance.runtime,
      'isBookmarked': instance.isBookmarked,
    };
