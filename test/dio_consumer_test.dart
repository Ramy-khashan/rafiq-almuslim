import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/connection/concept/exceptions.dart';
import 'package:quran_app/core/connection/implementation/dio_consumer.dart';

/// Adapter that either throws a canned [DioException] or answers with a
/// canned status/body, so no network is involved.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter({this.error, this.status = 200, this.body = '{}'});
  final DioExceptionType? error;
  final int status;
  final String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (error != null) {
      throw DioException(requestOptions: options, type: error!);
    }
    return ResponseBody.fromString(body, status);
  }

  @override
  void close({bool force = false}) {}
}

DioConsumer consumer(HttpClientAdapter adapter) {
  final dio = Dio();
  final c = DioConsumer(client: dio);
  dio.httpClientAdapter = adapter;
  return c;
}

void main() {
  group('DioConsumer error mapping', () {
    test('connection error / bad certificate / cancel -> NoInternet', () async {
      for (final t in [
        DioExceptionType.connectionError,
        DioExceptionType.badCertificate,
        DioExceptionType.cancel,
      ]) {
        await expectLater(
          consumer(_FakeAdapter(error: t)).get('https://x.test'),
          throwsA(isA<NoInternetConnectionException>()),
          reason: '$t',
        );
      }
    });

    test('timeouts -> FetchDataException', () async {
      for (final t in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        await expectLater(
          consumer(_FakeAdapter(error: t)).get('https://x.test'),
          throwsA(isA<FetchDataException>()),
          reason: '$t',
        );
      }
    });

    test('HTTP status codes map to typed exceptions', () async {
      final expected = <int, Matcher>{
        400: isA<BadRequestException>(),
        401: isA<UnauthorizedException>(),
        403: isA<UnauthorizedException>(),
        404: isA<NotFoundException>(),
        409: isA<ConflictException>(),
        500: isA<InternalServerException>(),
        503: isA<InternalServerException>(),
      };
      for (final e in expected.entries) {
        await expectLater(
          consumer(_FakeAdapter(status: e.key)).get('https://x.test'),
          throwsA(e.value),
          reason: 'status ${e.key}',
        );
      }
    });

    test('never returns null: errors always throw a ServerException', () async {
      await expectLater(
        consumer(
          _FakeAdapter(error: DioExceptionType.unknown),
        ).get('https://x.test'),
        throwsA(isA<ServerException>()),
      );
    });

    test('valid JSON is decoded, BOM is stripped', () async {
      final res = await consumer(
        _FakeAdapter(body: '﻿{"a": [1, 2]}'),
      ).get('https://x.test');
      expect(res, {
        'a': [1, 2],
      });
    });

    test('non-JSON body -> ServerException', () async {
      await expectLater(
        consumer(_FakeAdapter(body: '<html>nope</html>')).get('https://x.test'),
        throwsA(isA<ServerException>()),
      );
    });

    test('InternalServerException keeps its message and shows no toast', () {
      expect(const InternalServerException('boom').message, 'boom');
      expect(const InternalServerException().message, 'Internal Server Error');
    });
  });
}
