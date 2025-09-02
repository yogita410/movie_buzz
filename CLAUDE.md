O# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Flutter mobile application project named "movie_buzz" - a cross-platform app that supports Android, iOS, Web, Linux, macOS, and Windows. The project follows Flutter's standard structure with platform-specific directories and a Dart codebase in the `lib/` directory.

## Development Commands

### Core Flutter Commands
- `flutter run` - Run the app on an attached device or emulator
- `flutter run -d web` - Run the app in a web browser
- `flutter build apk --release` - Build release Android APK
- `flutter build apk --debug` - Build debug Android APK
- `flutter build ios` - Build iOS app (requires macOS)
- `flutter build web` - Build web version

### Development & Testing
- `flutter test` - Run unit and widget tests
- `flutter analyze` - Run static analysis on Dart code
- `flutter clean` - Clean build artifacts and caches
- `flutter pub get` - Install dependencies
- `flutter pub upgrade` - Upgrade dependencies
- `flutter doctor` - Check Flutter installation and environment
- `flutter packages pub run build_runner build` - Generate code for models

### Hot Reload Development
- Press `r` in terminal during `flutter run` for hot reload
- Press `R` for hot restart
- Press `q` to quit

### Important Setup Notes
- **API Key Required**: Replace `YOUR_API_KEY_HERE` in `lib/core/constants/api_constants.dart` with your actual TMDB API key
- **Network Permissions**: Ensure the app has internet permissions for API calls
- **TMDB Account**: Get free API key from [TMDB](https://www.themoviedb.org/settings/api)

## Architecture

### Project Structure
- `lib/` - Main Dart source code
- `test/` - Unit and widget tests
- `android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/` - Platform-specific code
- `pubspec.yaml` - Dependencies and project configuration
- `analysis_options.yaml` - Dart analyzer configuration using flutter_lints

### Current State
The project is currently a standard Flutter template with:
- Material Design theme using Material 3
- Single counter demo page (MyHomePage)
- Basic StatefulWidget structure
- Standard Flutter dependencies (flutter, cupertino_icons)
- Flutter lints enabled for code quality

### Code Quality
- Uses `flutter_lints` package with strict linting rules
- Analysis options configured in `analysis_options.yaml`
- Follows Flutter/Dart conventions for widget structure and state management