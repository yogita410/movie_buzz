import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/response/movie.dart';
import '../utils/resource.dart';
import '../constants/app_colors.dart';
import '../widgets/movie_card.dart';
import '../providers/bookmarks_provider.dart';
import 'movie_detail_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookmarksProvider>().loadBookmarkedMovies();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.secondary,
        onRefresh: () => context.read<BookmarksProvider>().refreshBookmarks(),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            Consumer<BookmarksProvider>(
              builder: (context, viewModel, child) {
                final bookmarksState = viewModel.bookmarkedMovies;
                if (bookmarksState is Loading) {
                  return _buildLoadingSliverWidget();
                } else if (bookmarksState is Success) {
                  final movies = (bookmarksState as Success<List<Movie>>).data;
                  return movies.isEmpty
                      ? _buildEmptyStateSliverWidget()
                      : _buildMovieGridSliver(movies);
                } else if (bookmarksState is Error) {
                  return _buildErrorSliverWidget((bookmarksState as Error<List<Movie>>).message);
                } else {
                  return _buildLoadingSliverWidget();
                }
              },
            ),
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
        title: Text(
          'Bookmarked Movies',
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

  Widget _buildLoadingSliverWidget() {
    return const SliverFillRemaining(
      child: Center(
        child: CircularProgressIndicator(
          color: AppColors.accent,
        ),
      ),
    );
  }

  Widget _buildEmptyStateSliverWidget() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.bookmark_outline,
              size: 64,
              color: AppColors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'No bookmarked movies',
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start bookmarking movies to see them here',
              style: TextStyle(
                color: AppColors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
              ),
              onPressed: () {
                // Navigate back to home or search
                final tabController = DefaultTabController.of(context);
                if (tabController != null) {
                  tabController.animateTo(0); // Navigate to home tab
                }
              },
              child: const Text(
                'Explore Movies',
                style: TextStyle(color: AppColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieGridSliver(List movies) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.6,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final movie = movies[index];
            return MovieCard(
              movie: movie,
              width: double.infinity,
              height: 300,
              onTap: () => _navigateToMovieDetail(movie.id),
              onBookmarkTap: () => _showRemoveBookmarkDialog(movie),
            );
          },
          childCount: movies.length,
        ),
      ),
    );
  }

  Widget _buildErrorSliverWidget(String message) {
    return SliverFillRemaining(
      child: Center(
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
                  context.read<BookmarksProvider>().loadBookmarkedMovies(forceRefresh: true);
                },
                child: const Text('Retry', style: TextStyle(color: AppColors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRemoveBookmarkDialog(movie) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.secondary,
        title: const Text(
          'Remove Bookmark',
          style: TextStyle(color: AppColors.white),
        ),
        content: Text(
          'Remove "${movie.title}" from your bookmarks?',
          style: const TextStyle(color: AppColors.lightGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<BookmarksProvider>().removeBookmark(movie);
              _showSnackBar('Bookmark removed');
            },
            child: const Text(
              'Remove',
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
      ),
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