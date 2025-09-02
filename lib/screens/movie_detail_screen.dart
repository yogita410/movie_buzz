import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/response/movie.dart';
import '../services/deep_link_service.dart';
import '../utils/resource.dart';
import '../constants/app_colors.dart';
import '../constants/api_constants.dart';
import '../providers/movie_detail_provider.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
  });

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieDetailProvider>().loadMovieDetails(widget.movieId);
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Consumer<MovieDetailProvider>(
        builder: (context, provider, child) {
          final movieState = provider.movie;
          if (movieState is Loading) {
            return _buildLoadingWidget();
          } else if (movieState is Success) {
            final movie = (movieState as Success<Movie>).data;
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  expandedHeight: 300,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: Icon(
                        movie.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: movie.isBookmarked ? AppColors.accent : AppColors.white,
                      ),
                      onPressed: () => provider.toggleBookmark(),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share, color: AppColors.white),
                      onPressed: () => provider.shareMovie(),
                    ),
                  ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (movie.backdropPath != null)
                            CachedNetworkImage(
                              imageUrl: '${ApiConstants.originalImageBaseUrl}${movie.backdropPath}',
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: AppColors.darkGrey,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: AppColors.darkGrey,
                                child: const Icon(
                                  Icons.movie,
                                  size: 64,
                                  color: AppColors.grey,
                                ),
                              ),
                            ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  AppColors.primary.withOpacity(0.8),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Movie Poster
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: movie.posterPath != null
                                      ? '${ApiConstants.imageBaseUrl}${movie.posterPath}'
                                      : '',
                                  width: 120,
                                  height: 180,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: 120,
                                    height: 180,
                                    color: AppColors.darkGrey,
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    width: 120,
                                    height: 180,
                                    color: AppColors.darkGrey,
                                    child: const Icon(
                                      Icons.movie,
                                      size: 48,
                                      color: AppColors.grey,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Movie Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      movie.title??"",
                                      style: const TextStyle(
                                        color: AppColors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (movie.tagline != null && movie.tagline!.isNotEmpty)
                                      Text(
                                        movie.tagline!,
                                        style: const TextStyle(
                                          color: AppColors.grey,
                                          fontSize: 16,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${movie.voteAverage.toStringAsFixed(1)}/10',
                                          style: const TextStyle(
                                            color: AppColors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Text(
                                          '(${movie.voteCount} votes)',
                                          style: const TextStyle(
                                            color: AppColors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Release Date: ${movie.releaseDate}',
                                      style: const TextStyle(
                                        color: AppColors.lightGrey,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (movie.runtime != null)
                                      Text(
                                        'Runtime: ${movie.runtime} minutes',
                                        style: const TextStyle(
                                          color: AppColors.lightGrey,
                                          fontSize: 14,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Overview',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            movie.overview!=null && movie.overview.toString().isNotEmpty
                                ? movie.overview??""
                                : 'No overview available.',
                            style: const TextStyle(
                              color: AppColors.lightGrey,
                              fontSize: 16,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              );
          } else if (movieState is Error) {
            return _buildErrorWidget((movieState as Error<Movie>).message);
          } else {
            return _buildLoadingWidget();
          }
        },
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.accent,
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.grey,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
              ),
              onPressed: () {
                context.read<MovieDetailProvider>().loadMovieDetails(widget.movieId);
              },
              child: const Text('Retry', style: TextStyle(color: AppColors.white)),
            ),
          ],
        ),
      ),
    );
  }
}