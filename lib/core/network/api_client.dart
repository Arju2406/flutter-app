import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

String normalizeBaseUrl(String value) {
  var url = value.trim();
  if (url.isEmpty) return url;
  if (!url.startsWith('http://') && !url.startsWith('https://')) {
    url = 'https://$url';
  }
  while (url.endsWith('/')) {
    url = url.substring(0, url.length - 1);
  }
  return url;
}

class ApiClient {
  ApiClient({required String baseUrl}) : _baseUrl = normalizeBaseUrl(baseUrl) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 45),
        sendTimeout: const Duration(seconds: 25),
        headers: {'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (token != null && token!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  late final Dio _dio;
  String _baseUrl;
  String? token;

  String get baseUrl => _baseUrl;

  void setBaseUrl(String value) {
    _baseUrl = normalizeBaseUrl(value);
    _dio.options.baseUrl = _baseUrl;
  }

  void setToken(String? value) => token = value;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _run(() => _dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? data, Map<String, dynamic>? query}) =>
      _run(() => _dio.post(path, data: data, queryParameters: query));

  Future<dynamic> patch(String path, {Object? data}) =>
      _run(() => _dio.patch(path, data: data));

  Future<dynamic> delete(String path) => _run(() => _dio.delete(path));

  Future<dynamic> _run(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      String message;
      if (data is Map && data['detail'] != null) {
        message = data['detail'].toString();
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        message = 'Cannot reach the API. Check the server URL and tunnel, then try again.';
      } else if (status == 401) {
        message = 'Your session has expired. Please sign in again.';
      } else {
        message = e.message ?? 'Something went wrong. Please try again.';
      }
      throw ApiException(message, statusCode: status);
    }
  }
}
