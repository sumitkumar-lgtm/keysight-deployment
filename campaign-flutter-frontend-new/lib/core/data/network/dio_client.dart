// ignore_for_file: strict_raw_type, inference_failure_on_function_invocation

import 'dart:developer';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:campaign_flutter_frontend/core/data/api/api_exception.dart';
import 'package:campaign_flutter_frontend/core/data/api/error_intecptors.dart';
import 'package:campaign_flutter_frontend/core/data/api/typedef.dart';
import 'package:campaign_flutter_frontend/core/data/network/endpoints.dart';
import 'package:campaign_flutter_frontend/core/data/repositories/app_repository.dart';
import 'package:campaign_flutter_frontend/core/di/service_locator.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioClient {
  DioClient(this._dio) {
    initialize();
  }
  final Dio _dio;
  final Dio unAuthorizedDio = Dio();

  void initialize() {
    _dio
      ..options.baseUrl = Endpoints.baseUrl
      ..options.headers = {Headers.contentTypeHeader: 'application/json'}
      ..options.responseType = ResponseType.json
      ..interceptors.addAll([
        PrettyDioLogger(
          requestBody: true,
          maxWidth: 120,
          requestHeader: true,
          logPrint: (final s) {
            log(s.toString());
          },
        ),
        InterceptorsWrapper(
          onResponse: (final e, final handler) {
            final data = e.data;
            if (data is Map<String, dynamic> && data.containsKey('status')) {
              if (data['status'] == 'error') {
                throw ServerException(
                  message: data['message'].toString(),
                  code: e.statusCode ?? 500,
                );
              }
            }
            handler.next(e);
          },
          onError: ErrorInterceptor().errorInterceptor,
        ),
      ]);

    unAuthorizedDio
      ..options.baseUrl = Endpoints.baseUrl
      ..options.headers = {Headers.contentTypeHeader: 'application/json'}
      ..options.responseType = ResponseType.json
      ..interceptors.addAll([
        PrettyDioLogger(
          requestBody: true,
          maxWidth: 120,
          responseBody: false,
          logPrint: (final s) {
            log(s.toString());
          },
        ),
      ]);
  }

  void addInterceptor(final InterceptorsWrapper interceptorsWrapper) {
    _dio.interceptors.add(interceptorsWrapper);
  }

  Future<void> updateRefreshToken() async {
    final token = await _readRefreshToken();
    _dio.options.headers['Authorization'] = 'Bearer $token';
    // _dio.options.headers['Cookie'] = 'Authorization=$token';
    // log(token.toString());
  }

  Future<void> updateAuthToken() async {
    final token = await _readAccessToken();
    _dio.options.headers['Authorization'] = 'Bearer $token';
    // _dio.options.headers['Cookie'] = 'Authorization=$token';
    // log(token.toString());
  }

  Future<String?> _readAccessToken() {
    return getIt<AppRepository>().readAccessToken();
  }

  Future<String?> _readRefreshToken() {
    return getIt<AppRepository>().readRefreshToken();
  }

  // Get:-----------------------------------------------------------------------
  Future<Response<Map<String, dynamic>>> get(
    final String url, {
    final Map<String, dynamic>? queryParameters,
    final Options? options,
  }) async {
    try {
      return await _dio.get<Map<String, dynamic>>(
        url,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> getWithOption(
    final String url, {
    final Map<String, dynamic>? queryParameters,
    final Options? options,
  }) async {
    try {
      return await _dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Get:-----------------------------------------------------------------------
  Future<Response<List<dynamic>>> getList(
    final String url, {
    final Map<String, dynamic>? queryParameters,
    final Options? options,
  }) async {
    try {
      return await _dio.get<List<dynamic>>(
        url,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      rethrow;
    }
  }

  ExceptionOrResponse callAPI(
    final Future<Response<Map<String, dynamic>>> Function() apiCall,
  ) async {
    try {
      final response = await apiCall();
      return Right(response);
    } catch (e) {
      if (e is! DioException) {
        rethrow;
      }
      final error = e.error;
      if (error is APIException) {
        return Left(error);
      }
      if (error is SocketException) {
        return Left(NetworkException(code: 0));
      }

      if (e.response != null && e.response?.data is Map<String, dynamic>) {
        return Left(
          ServerException(
            code: e.response!.statusCode!,
            message: (e.response?.data as Map<String, dynamic>?)?['message']
                    ?.toString() ??
                'Unknown error',
          ),
        );
      }

      return Left(
        ServerException(
          code: 500,
          message: 'Something Went Wrong',
        ),
      );
    }
  }

  DioClient withBaseUrl(final String base) {
    _dio.options.baseUrl = base;
    return DioClient(_dio);
  }

  // Post:----------------------------------------------------------------------
  Future<Response<Map<String, dynamic>>> post(
    final String uri, {
    final dynamic data,
    final Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post<Map<String, dynamic>>(
        uri,
        data: data,
        queryParameters: queryParameters,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Patch:----------------------------------------------
  Future<Response<Map<String, dynamic>>> patch(
    final String uri, {
    final dynamic data,
    final Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.patch<Map<String, dynamic>>(
        uri,
        data: data,
        queryParameters: queryParameters,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Put:-----------------------------------------------------------------------
  Future<Response<Map<String, dynamic>>> put(
    final String uri, {
    final dynamic data,
    final Map<String, dynamic>? queryParameters,
    final Options? options,
  }) async {
    try {
      return await _dio.put<Map<String, dynamic>>(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Delete:--------------------------------------------------------------------
  Future<Response<Map<String, dynamic>>> delete(
    final String uri, {
    final dynamic data,
    final Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.delete<Map<String, dynamic>>(
        uri,
        data: data,
        queryParameters: queryParameters,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Get:-----------------------------------------------------------------------
  Future<Response<Map<String, dynamic>>> getWithCustomUrl(
    final String baseUrl,
    final String url, {
    final Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final customDio = _dio;
      customDio.options.baseUrl = baseUrl;
      return await customDio.get<Map<String, dynamic>>(
        url,
        queryParameters: queryParameters,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Post:----------------------------------------------------------------------
  Future<Response<Map<String, dynamic>>> postWithCustomUrl(
    final String baseUrl,
    final String uri, {
    final dynamic data,
  }) async {
    try {
      final customDio = _dio;
      customDio.options.baseUrl = baseUrl;
      return await customDio.post<Map<String, dynamic>>(
        uri,
        data: data,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response<Map<String, dynamic>>> putWithCustomUrl(
    final String baseUrl,
    final String uri, {
    final dynamic data,
    final Options? options,
  }) async {
    try {
      final customDio = _dio;
      customDio.options.baseUrl = baseUrl;
      return await customDio.put<Map<String, dynamic>>(
        uri,
        data: data,
        options: options,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Patch
  Future<Response<Map<String, dynamic>>> patchWithCustomUrl(
    final String baseUrl,
    final String uri, {
    final dynamic data,
  }) async {
    try {
      final customDio = _dio;
      customDio.options.baseUrl = baseUrl;
      return await customDio.patch<Map<String, dynamic>>(
        uri,
        data: data,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response<dynamic>> retry(final RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return _dio.request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}
