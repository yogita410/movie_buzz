# Movie Buzz 🎬

A Flutter movie discovery app that lets you explore trending movies, search for your favorites, and bookmark movies for later viewing. Built with MVVM architecture, Provider state management, and SQFlite for offline support.

## Features

✅ **Home Screen**: Browse trending movies and now playing movies  
✅ **Movie Details**: View detailed information about movies with poster, ratings, and overview  
✅ **Search**: Search for movies with real-time debounced typing  
✅ **Bookmarks**: Save favorite movies and view them offline  
✅ **Offline Support**: App works offline with cached data using SQFlite  
✅ **Movie Sharing**: Share movies with deep links  
✅ **Pull to Refresh**: Refresh movie data with pull gesture  
✅ **Dark Theme**: Beautiful dark theme UI inspired by popular movie apps  

## Architecture

- **MVVM Pattern**: Model-View-ViewModel architecture for clean separation of concerns
- **Repository Pattern**: Data layer abstraction for API and local database
- **Provider**: State management using Provider package
- **SQFlite**: Local database for offline movie storage
- **Retrofit + Dio**: Type-safe API client with robust error handling

## Setup Instructions

### Prerequisites
- Flutter SDK (3.3.0 or higher)
- Android Studio / VS Code
- Android/iOS emulator or physical device

### API Setup
1. Get your API key from [The Movie Database (TMDb)](https://www.themoviedb.org/settings/api)
2. Replace `YOUR_API_KEY_HERE` in `lib/core/constants/api_constants.dart` with your actual API key:
   ```dart
   static const String apiKey = 'your_actual_api_key_here';
   ```

### Installation
1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Generate code:
   ```bash
   flutter packages pub run build_runner build
   ```
4. Run the app:
   ```bash
   flutter run
   ```

### Building APK
```bash
flutter build apk --release
```

## Project Structure

```
lib/
├── core/
│   ├── constants/          # App constants (API endpoints, colors)
│   ├── services/           # Core services (Database, Dio, DI)
│   └── utils/              # Utility classes (Resource wrapper)
├── data/
│   ├── datasources/        # API services with Retrofit
│   ├── models/             # Data models with JSON serialization
│   └── repositories/       # Repository implementations
└── presentation/
    ├── screens/            # UI screens
    ├── viewmodels/         # ViewModels for state management
    └── widgets/            # Reusable UI components
```

## Key Technologies

- **Flutter**: Cross-platform mobile framework
- **Provider**: State management solution
- **Retrofit + Dio**: HTTP client with code generation
- **SQFlite**: Local SQLite database
- **Cached Network Image**: Image caching and loading
- **Connectivity Plus**: Network connectivity detection
- **Share Plus**: Native sharing functionality
- **Shimmer**: Loading skeleton animations

## Features Implementation

### 1. Home Screen
- Displays trending movies and now playing movies from TMDb API
- Horizontal scrollable movie lists
- Pull-to-refresh functionality
- Bookmark toggle on each movie card

### 2. Movie Details
- Full movie information with backdrop image
- Movie poster, rating, release date, runtime
- Bookmark and share functionality
- Deep link support for shared movies

### 3. Search with Debouncing
- Real-time search with 500ms debouncing
- Grid layout for search results
- Offline search in local database
- Empty states and error handling

### 4. Bookmarks Management
- Local storage of bookmarked movies
- Grid view of saved movies
- Remove bookmark functionality
- Empty state when no bookmarks

### 5. Offline Support
- All API responses cached in SQFlite database
- App works completely offline after initial data load
- Cache expiration logic (24 hours)
- Bookmark persistence across app restarts

### 6. Deep Linking (Bonus)
- Custom URL scheme: `moviebuzz://movie/{id}`
- Share movies with deep links
- Navigate directly to movie details from shared links

## API Integration

The app uses [The Movie Database (TMDb) API](https://developers.themoviedb.org/3) for:
- Trending movies (`/trending/movie/week`)
- Now playing movies (`/movie/now_playing`)
- Movie search (`/search/movie`)
- Movie details (`/movie/{id}`)

## Database Schema

### Movies Table
- `id`, `title`, `overview`, `poster_path`, `backdrop_path`
- `release_date`, `vote_average`, `vote_count`, `genre_ids`
- `tagline`, `runtime`, `is_bookmarked`
- `is_trending`, `is_now_playing`, `last_updated`

### Bookmarks Table
- `id`, `movie_id`, `created_at`

## Error Handling

- Network connectivity checks
- Graceful fallback to local data
- User-friendly error messages
- Retry mechanisms for failed requests

## Performance Optimizations

- Image caching with `cached_network_image`
- Database indexing for fast queries
- Debounced search to reduce API calls
- Shimmer loading placeholders
- Efficient state management with Provider

## Future Enhancements

- Movie trailers and videos
- User reviews and ratings  
- Advanced filtering and sorting
- Movie recommendations
- Watch later functionality
- Social sharing integration

## Contributing

Feel free to open issues and pull requests for improvements!

## License

This project is licensed under the MIT License - see the LICENSE file for details.