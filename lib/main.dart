import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movie_buzz/providers/bookmarks_provider.dart';
import 'package:movie_buzz/providers/home_provider.dart';
import 'package:movie_buzz/providers/movie_detail_provider.dart';
import 'package:movie_buzz/providers/search_provider.dart';
import 'package:provider/provider.dart';
import 'services/dependency_injection.dart';
import 'services/deep_link_service.dart';
import 'constants/app_colors.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependencies
  await DependencyInjection.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HomeProvider(DependencyInjection.movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SearchProvider(DependencyInjection.movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => MovieDetailProvider(DependencyInjection.movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => BookmarksProvider(DependencyInjection.movieRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Movie Buzz',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.red,
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.primary,
          useMaterial3: true,
          textTheme: GoogleFonts.poppinsTextTheme(),
          colorScheme: ColorScheme.dark(
            primary: AppColors.accent,
            secondary: AppColors.secondary,
            surface: AppColors.secondary,
            background: AppColors.primary,
          ),
        ),
        home: const MainScreen(),
      ),
    );
  }
}
