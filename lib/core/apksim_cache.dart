import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;

const bool kApksim = bool.fromEnvironment('APKSIM');

final CacheManager? apksimCacheManager = kApksim
    ? CacheManager(Config('apksimImages', fileService: _BufferedFileService()))
    : null;

/// apksim only: download the whole image at once (like the API calls)
/// instead of streaming it, because streaming stalls there.
class _BufferedFileService extends FileService {
  final http.Client _client =
      http.Client(); // OkHttp, we're inside runWithClient

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final sw = Stopwatch()..start();
    final r = await _client
        .get(Uri.parse(url), headers: headers)
        .timeout(const Duration(seconds: 20));
    debugPrint(
      'IMG OK ${r.statusCode} ${r.bodyBytes.length}B '
      '${sw.elapsedMilliseconds}ms $url',
    );
    return HttpGetResponse(
      http.StreamedResponse(
        Stream.value(r.bodyBytes),
        r.statusCode,
        contentLength: r.bodyBytes.length,
        headers: r.headers,
        request: r.request,
      ),
    );
  }
}
