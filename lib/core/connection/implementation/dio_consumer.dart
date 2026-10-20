import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../concept/exceptions.dart';
import '../concept/status_code.dart';
import '../interfaces/api_consumer.dart';

dynamic _decodeJson(String body) => jsonDecode(body);

class DioConsumer implements ApiConsumer {
  final Dio client;

  DioConsumer({required this.client}) {
    (client.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final httpClient = HttpClient();
      // Allow self-signed certificates in debug builds only.
      // In release builds, standard certificate validation is enforced.
      if (kDebugMode) {
        httpClient.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
      }
      return httpClient;
    };

    client.options
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 15)
      ..sendTimeout = const Duration(seconds: 10)
      ..responseType = ResponseType.plain
      ..followRedirects = true
      ..maxRedirects = 5
      ..validateStatus = (status) {
        return status != null && status < StatusCode.badRequest;
      };

    // if (kDebugMode) {
    //   client.interceptors.addAll([
    //     HttpFormatter(),
    //   ]);
    // }
  }

  @override
  Future get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await client.get(path, queryParameters: queryParameters);
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      handleDioError(error);
    }
  }

  @override
  Future post(
    String path, {
    Map<String, dynamic>? body,
    bool formDataIsEnabled = false,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await client.post(
        path,
        queryParameters: queryParameters,
        data: formDataIsEnabled ? FormData.fromMap(body!) : body,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      handleDioError(error);
    }
  }

  @override
  Future delete(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await client.delete(
        path,
        queryParameters: queryParameters,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      handleDioError(error);
    }
  }

  @override
  Future put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await client.put(
        path,
        queryParameters: queryParameters,
        data: body,
      );
      return _handleResponseAsJson(response);
    } on DioException catch (error) {
      handleDioError(error);
    }
  }

  /// Bodies larger than this are decoded in a background isolate so the
  /// Quran editions (1-2 MB each) never block a frame.
  static const int _isolateDecodeThreshold = 100 * 1024;

  Future<dynamic> _handleResponseAsJson(Response<dynamic> response) async {
    var body = response.data.toString();
    // Some endpoints (hisnmuslim) prefix the JSON with a UTF-8 BOM.
    if (body.isNotEmpty && body.codeUnitAt(0) == 0xFEFF) {
      body = body.substring(1);
    }
    try {
      return body.length > _isolateDecodeThreshold
          ? await compute(_decodeJson, body)
          : jsonDecode(body);
    } on FormatException {
      throw ServerException(
        'Invalid response from server (expected JSON). Status: ${response.statusCode}',
      );
    }
  }

  /// Always throws a [ServerException] subtype; never returns normally.
  Never handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        throw const FetchDataException();
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
        throw const NoInternetConnectionException();
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode ?? 0;
        if (code == StatusCode.badRequest) throw const BadRequestException();
        if (code == StatusCode.unauthorized || code == StatusCode.forbidden) {
          throw const UnauthorizedException();
        }
        if (code == StatusCode.notFound) throw const NotFoundException();
        if (code == StatusCode.confilct) throw const ConflictException();
        if (code >= StatusCode.internalServerError) {
          throw const InternalServerException();
        }
        throw FetchDataException('HTTP $code');
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          throw const NoInternetConnectionException();
        }
        throw ServerException(error.message ?? error.error?.toString());
    }
  }
}
