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

- **MVVM Pattern**: Model-View-provider architecture for clean separation of concerns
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

## Contributing

Feel free to open issues and pull requests for improvements!

## License

This project is licensed under the MIT License - see the LICENSE file for details.