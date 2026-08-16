import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../error/exceptions.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 90), // Groq pipeline slow ho sakta hai
        sendTimeout: const Duration(seconds: 60),
        headers: {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: false, // base64 audio console flood kar deta hai
        error: true,
      ),
    );
  }

  Future<Map<String, dynamic>> post(
      String path, {
        Map<String, dynamic>? data,
        FormData? formData,
      }) async {
    try {
      final res = await _dio.post(path, data: formData ?? data);
      return _unwrap(res);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<dynamic> get(String path) async {
    try {
      final res = await _dio.get(path);
      final body = res.data as Map<String, dynamic>;
      if (body['success'] != true) {
        throw ServerException(body['message']?.toString() ?? 'Request failed');
      }
      return body['data'];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Map<String, dynamic> _unwrap(Response res) {
    final body = res.data as Map<String, dynamic>;
    if (body['success'] != true) {
      throw ServerException(body['message']?.toString() ?? 'Request failed');
    }
    return body['data'] as Map<String, dynamic>;
  }

  Exception _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return NetworkException('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return NetworkException('Cannot reach server. Is the backend running?');
      default:
        final data = e.response?.data;
        final msg = data is Map
            ? (data['message']?.toString() ?? 'Something went wrong')
            : 'Something went wrong';
        return ServerException(msg, statusCode: e.response?.statusCode);
    }
  }
}