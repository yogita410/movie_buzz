import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/dio_client.dart';
import '../services/movie_api_service.dart';
import '../repositories/movie_repository.dart';
import '../services/database_service.dart';

class DependencyInjection {
  static late MovieApiService _movieApiService;
  static late MovieRepository _movieRepository;
  static late DatabaseService _databaseService;
  static late Connectivity _connectivity;

  static Future<void> init() async {
    // Initialize Dio client
    DioClient().init();

    // Initialize services
    _movieApiService = MovieApiService(DioClient().dio);
    _databaseService = DatabaseService();
    _connectivity = Connectivity();

    // Initialize repository
    _movieRepository = MovieRepositoryImpl(
      _movieApiService,
      _databaseService,
      _connectivity,
    );

    // Initialize database
    await _databaseService.database;
  }

  static MovieRepository get movieRepository => _movieRepository;
  static DatabaseService get databaseService => _databaseService;
}