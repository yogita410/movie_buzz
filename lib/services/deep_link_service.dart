import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_links/app_links.dart';

import '../screens/movie_detail_screen.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  static const String moviePath = '/movie/';
  
  final AppLinks _appLinks = AppLinks();

  Future<void> initAppLinks(BuildContext context) async {
    // Handle initial link when app is opened from a link
    final Uri? initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      await handleDeepLink(initialLink.toString(), context);
    }

    _appLinks.uriLinkStream.listen((Uri uri) {
      handleDeepLink(uri.toString(), context);
    });
  }

  Future<void> handleDeepLink(String link, BuildContext context) async {
    final uri = Uri.parse(link);

    if (uri.scheme == "moviebuzz" && uri.host == "movie") {
      final path = uri.path;
      
      if (path.startsWith(moviePath)) {
        final movieIdStr = path.substring(moviePath.length);
        final movieId = int.tryParse(movieIdStr);
        
        if (movieId != null) {
          _navigateToMovieDetail(context, movieId);
        }
      }
    }
  }

  void _navigateToMovieDetail(BuildContext context, int movieId) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => MovieDetailScreen(movieId: movieId),
      ),
      (route) => route.isFirst,
    );
  }


  String generateMovieCustomSchemeLink(int movieId) {
    // Custom scheme for direct app opening
    return 'moviebuzz://movie/$movieId';
  }

  String generateShareText(int movieId, String title, String overview, double rating) {
    final customScheme = generateMovieCustomSchemeLink(movieId);
    
    return '''
Check out this movie: $title

$overview

Rating: $rating/10

📱 Direct link: $customScheme
<a href="moviebuzz://movie/803796">Open in MovieBuzz</a>
    ''';
  }

  Future<bool> canLaunchDeepLink(String link) async {
    final uri = Uri.parse(link);
    return await canLaunchUrl(uri);
  }
}