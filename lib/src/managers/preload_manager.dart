import 'dart:async';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Handles pre-caching of upcoming media to ensure zero-latency transitions.
class PreloadManager {
  static final PreloadManager _instance = PreloadManager._internal();
  factory PreloadManager() => _instance;
  PreloadManager._internal();

  final BaseCacheManager _cacheManager = DefaultCacheManager();

  /// Starts pre-loading a list of URLs.
  Future<void> preloadSources(List<String> urls) async {
    for (final url in urls) {
      unawaited(_cacheManager.downloadFile(url));
    }
  }

  /// Warms up a specific URL for immediate playback.
  Future<void> warmUp(String url) async {
    await _cacheManager.getFileFromCache(url);
    // If not in cache, start downloading
    unawaited(_cacheManager.downloadFile(url));
  }
}
