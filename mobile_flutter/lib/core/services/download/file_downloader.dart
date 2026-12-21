import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

/// Downloads a single URL to [dest] atomically: the bytes are written to a
/// `.part` file which is renamed only after the transfer completes, so an
/// interrupted download never leaves a truncated file at the final path.
class FileDownloader {
  FileDownloader._();

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 60),
      followRedirects: true,
      maxRedirects: 5,
      validateStatus: (s) => s != null && s < 400,
    ),
  );

  /// At most this many transfers run at once; the rest wait their turn.
  static const int maxConcurrent = 3;
  static int _running = 0;
  static final List<Completer<void>> _waiting = [];

  static Future<void> _acquire() async {
    if (_running < maxConcurrent) {
      _running++;
      return;
    }
    final c = Completer<void>();
    _waiting.add(c);
    await c.future; // the slot is handed over by _release
  }

  static void _release() {
    if (_waiting.isNotEmpty) {
      _waiting.removeAt(0).complete(); // hand the slot to the next waiter
    } else {
      _running--;
    }
  }

  static Future<File> download(
    String url,
    File dest, {
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
    int retries = 2,
  }) async {
    await _acquire();
    try {
      return await _download(
        url,
        dest,
        cancelToken: cancelToken,
        onProgress: onProgress,
        retries: retries,
      );
    } finally {
      _release();
    }
  }

  static Future<File> _download(
    String url,
    File dest, {
    CancelToken? cancelToken,
    void Function(int received, int total)? onProgress,
    int retries = 2,
  }) async {
    if (cancelToken?.isCancelled ?? false) {
      throw DioException.requestCancelled(
        requestOptions: RequestOptions(path: url),
        reason: 'cancelled',
      );
    }
    await dest.parent.create(recursive: true);
    final part = File('${dest.path}.part');
    Object? lastError;
    for (var attempt = 0; attempt <= retries; attempt++) {
      try {
        await _dio.download(
          url,
          part.path,
          cancelToken: cancelToken,
          onReceiveProgress: onProgress,
        );
        if (await dest.exists()) await dest.delete();
        return await part.rename(dest.path);
      } on DioException catch (e) {
        lastError = e;
        if (CancelToken.isCancel(e)) {
          try {
            if (await part.exists()) await part.delete();
          } catch (_) {}
          rethrow;
        }
        // A 404 will not fix itself on retry.
        if (e.response?.statusCode == 404) break;
        if (attempt < retries) {
          await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
        }
      }
    }
    try {
      if (await part.exists()) await part.delete();
    } catch (_) {}
    throw lastError ?? Exception('download failed');
  }
}
