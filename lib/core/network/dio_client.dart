import 'package:dio/dio.dart';
import 'package:team_workspace/core/constants/app_constants.dart';

class DioClient {
  DioClient({required this.dio, String? baseUrl}) {
    dio.options = BaseOptions(
      baseUrl: baseUrl ?? AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: <String, dynamic>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  final Dio dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => dio.get<T>(path, queryParameters: queryParameters, options: options);

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => dio.post<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
  );

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => dio.patch<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    options: options,
  );
}
