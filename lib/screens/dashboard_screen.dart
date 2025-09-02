import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/deep_link_service.dart';
import 'bookmarks_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;
  final DeepLinkService _deepLinkService = DeepLinkService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
    });
    _initDeepLinks();
  }

  void _initDeepLinks() {
    // Initialize app links using the deep link service
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _deepLinkService.initAppLinks(context);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: TabBarView(
          controller: _tabController,
          children: const [
            HomeScreen(),
            SearchScreen(),
            BookmarksScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.secondary,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: TabBar(
            controller: _tabController,
            indicator: const BoxDecoration(),
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.grey,
            labelStyle: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle:  GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.normal,
            ),
            tabs: [
              Tab(
                icon: Icon(
                  _currentIndex == 0 ? Icons.home : Icons.home_outlined,
                  size: 24,
                ),
                text: 'Home',
              ),
              Tab(
                icon: Icon(
                  _currentIndex == 1 ? Icons.search : Icons.search_outlined,
                  size: 24,
                ),
                text: 'Search',
              ),
              Tab(
                icon: Icon(
                  _currentIndex == 2 ? Icons.bookmark : Icons.bookmark_outline,
                  size: 24,
                ),
                text: 'Bookmarks',
              ),
            ],
          ),
        ),
      ),
    );
  }
}