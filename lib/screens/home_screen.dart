import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/response/movie.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_list_shimmer.dart';
import '../utils/resource.dart';
import '../constants/app_colors.dart';
import '../providers/home_provider.dart';
import 'movie_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().loadMovies();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.secondary,
        onRefresh: () => context.read<HomeProvider>().refreshMovies(),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            _buildTrendingSection(),
            _buildNowPlayingSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title:  Text(
          'Movie Buzz',
          style:GoogleFonts.poppins(
            color: AppColors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
      ),
    );
  }

  Widget _buildTrendingSection() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Trending Movies',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTrendingTabs(),
              ],
            ),
          ),
          Consumer<HomeProvider>(
            builder: (context, provider, child) {
              final trendingState = provider.trendingMovies;
              if (trendingState is Loading) {
                return const MovieListShimmer();
              } else if (trendingState is Success) {
                final movies = (trendingState as Success<List<Movie>>).data;
                return SizedBox(
                  height: 250,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: movies.length + (provider.trendingHasMorePages ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == movies.length) {
                        return _buildLoadMoreCard(
                          isLoading: provider.isLoadingMoreTrending,
                          onTap: () => provider.loadMoreTrendingMovies(),
                        );
                      }
                      final movie = movies[index];
                      return MovieCard(
                        movie: movie,
                        onTap: () => _navigateToMovieDetail(movie.id),
                        onBookmarkTap: () => provider.toggleBookmark(movie),
                      );
                    },
                  ),
                );
              } else if (trendingState is Error) {
                return _buildErrorWidget((trendingState as Error<List<Movie>>).message);
              } else {
                return const MovieListShimmer();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNowPlayingSection() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 32, 16, 16),
            child: Text(
              'Now Playing',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Consumer<HomeProvider>(
            builder: (context, provider, child) {
              final nowPlayingState = provider.nowPlayingMovies;
              if (nowPlayingState is Loading) {
                return const MovieListShimmer();
              } else if (nowPlayingState is Success) {
                final movies = (nowPlayingState as Success<List<Movie>>).data;
                return SizedBox(
                  height: 250,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: movies.length + (provider.nowPlayingHasMorePages ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == movies.length) {
                        return _buildLoadMoreCard(
                          isLoading: provider.isLoadingMoreNowPlaying,
                          onTap: () => provider.loadMoreNowPlayingMovies(),
                        );
                      }
                      final movie = movies[index];
                      return MovieCard(
                        movie: movie,
                        onTap: () => _navigateToMovieDetail(movie.id),
                        onBookmarkTap: () => provider.toggleBookmark(movie),
                      );
                    },
                  ),
                );
              } else if (nowPlayingState is Error) {
                return _buildErrorWidget((nowPlayingState as Error<List<Movie>>).message);
              } else {
                return const MovieListShimmer();
              }
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildLoadMoreCard({required bool isLoading, required VoidCallback onTap}) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        color: AppColors.secondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.accent.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: AppColors.accent,
                      strokeWidth: 2,
                    ),
                  )
                else
                  const Icon(
                    Icons.add,
                    color: AppColors.accent,
                    size: 32,
                  ),
                const SizedBox(height: 8),
                Text(
                  isLoading ? 'Loading...' : 'Load More',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.grey,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
              ),
              onPressed: () => context.read<HomeProvider>().loadMovies(forceRefresh: true),
              child: const Text('Retry', style: TextStyle(color: AppColors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingTabs() {
    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        return Container(
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => provider.switchTrendingTab(0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: provider.selectedTrendingTab == 0 
                        ? AppColors.accent 
                        : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Day',
                      style: TextStyle(
                        color: provider.selectedTrendingTab == 0 
                          ? AppColors.white 
                          : AppColors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => provider.switchTrendingTab(1),
                  child: Container(
                    decoration: BoxDecoration(
                      color: provider.selectedTrendingTab == 1 
                        ? AppColors.accent 
                        : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Week',
                      style: TextStyle(
                        color: provider.selectedTrendingTab == 1 
                          ? AppColors.white 
                          : AppColors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateToMovieDetail(int movieId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MovieDetailScreen(movieId: movieId),
      ),
    );
  }
}