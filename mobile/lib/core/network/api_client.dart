// Dio API client with Supabase JWT interceptor
import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

class ApiClient {
  ApiClient._internal();

  static final ApiClient _instance = ApiClient._internal();
  static ApiClient get instance => _instance;

  late final Dio _dio;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    _dio = Dio(BaseOptions(
      baseUrl: const String.fromEnvironment('API_BASE_URL',
          defaultValue: 'http://10.0.2.2:3000/api/v1'),
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add auth interceptor
    _dio.interceptors.add(_AuthInterceptor());

    // Add logging in debug mode
    if (const bool.fromEnvironment('dart.vm.product') == false) {
      _dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        compact: true,
      ));
    }

    _initialized = true;
  }

  Dio get dio => _dio;

  // Convenience methods
  Future<Response<T>> get<T>(String path,
      {Map<String, dynamic>? queryParameters}) {
    return _dio.get<T>(path, queryParameters: queryParameters);
  }

  Future<Response<T>> post<T>(String path, {dynamic data}) {
    return _dio.post<T>(path, data: data);
  }

  Future<Response<T>> patch<T>(String path, {dynamic data}) {
    return _dio.patch<T>(path, data: data);
  }

  Future<Response<T>> delete<T>(String path) {
    return _dio.delete<T>(path);
  }
}

class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 - token expired, try to refresh
    if (err.response?.statusCode == 401) {
      try {
        await Supabase.instance.client.auth.refreshSession();
        // Retry the request with new token
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) {
          err.requestOptions.headers['Authorization'] =
              'Bearer ${session.accessToken}';
          final response = await Dio().fetch(err.requestOptions);
          return handler.resolve(response);
        }
      } catch (_) {
        // Refresh failed, will be handled by auth state listener
      }
    }
    return handler.next(err);
  }
}

// API response wrapper
class ApiResponse<T> {
  final T? data;
  final String? error;
  final int? statusCode;

  const ApiResponse({this.data, this.error, this.statusCode});

  bool get isSuccess => error == null && data != null;

  factory ApiResponse.fromResponse(Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      return ApiResponse<T>(
        data: response.data as T?,
        statusCode: response.statusCode,
      );
    }
    return ApiResponse<T>(
      error: response.data?['message'] ?? 'Request failed',
      statusCode: response.statusCode,
    );
  }
}

// Paginated response
class PaginatedResponse<T> {
  final List<T> data;
  final int total;
  final int limit;
  final int offset;

  const PaginatedResponse({
    required this.data,
    required this.total,
    required this.limit,
    required this.offset,
  });

  bool get hasMore => offset + limit < total;
  int get nextOffset => offset + limit;
}
