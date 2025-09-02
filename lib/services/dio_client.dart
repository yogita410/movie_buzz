import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;
  DioClient._internal();

  late final Dio _dio;

  Dio get dio => _dio;

  void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (object) {
          // Only log in debug mode
          if (true) {
            print(object);
          }
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add Bearer token to all requests
        //  options.headers['Authorization'] = 'Bearer ${ApiConstants.bearerToken}';
          handler.next(options);
        },
        onError: (error, handler) {
          // Handle common errors
          _handleDioError(error);
          handler.next(error);
        },
      ),
    );
  }

  void _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        print('Connection timeout: ${error.message}');
        break;
      case DioExceptionType.badResponse:
        print('Bad response: ${error.response?.statusCode} - ${error.response?.statusMessage}');
        break;
      case DioExceptionType.cancel:
        print('Request cancelled');
        break;
      case DioExceptionType.connectionError:
        print('Connection error: ${error.message}');
        break;
      case DioExceptionType.badCertificate:
        print('Bad certificate: ${error.message}');
        break;
      case DioExceptionType.unknown:
        print('Unknown error: ${error.message}');
        break;
    }
  }
}