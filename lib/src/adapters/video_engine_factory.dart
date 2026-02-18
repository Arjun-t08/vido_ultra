import 'package:flutter/foundation.dart';
import 'video_engine_adapter.dart';
import 'vlc_engine_adapter.dart';
import 'native_engine_adapter.dart';
import 'youtube_engine_adapter.dart';
import 'social_engine_adapter.dart';
import '../utils/media_detector.dart';
import '../models/video_source.dart';
import '../controllers/universal_video_controller.dart';

/// A centralized factory for instantiating video engine adapters.
///
/// This factory is a critical component of the **Dependency Inversion (DIP)**
/// principle, as it allows the controller to depend on abstractions rather
/// than concrete engine implementations.
class VideoEngineFactory {
  /// Creates and returns a concrete [VideoEngineBase] instance based
  /// on the specified [type].
  ///
  /// Requires an [onStateChanged] callback to facilitate state synchronization
  /// with the controller.
  static VideoEngineBase createAdapter({
    required VideoEngineType type,
    required VoidCallback onStateChanged,
    String? path, // Added path for auto-detection
  }) {
    // 1. YouTube Auto-Detection (Priority)
    if (path != null) {
      final detection = MediaDetector.detect(path);
      if (detection.type == MediaSourceType.youtube) {
        debugPrint('Vido Ultra Factory: Auto-routing to YouTube Engine.');
        return YouTubeEngineAdapter(onStateChanged: onStateChanged);
      }
      if (detection.type == MediaSourceType.facebook ||
          detection.type == MediaSourceType.instagram ||
          detection.type == MediaSourceType.tiktok ||
          detection.type == MediaSourceType.twitter) {
        debugPrint('Vido Ultra Factory: Auto-routing to Social Media Engine.');
        return SocialEngineAdapter(onStateChanged: onStateChanged);
      }
    }

    // 2. Web Fallback: VLC is not supported on web, redirect to Native
    if (kIsWeb && type == VideoEngineType.vlc) {
      debugPrint(
        'Vido Ultra Factory: VLC requested on Web. Falling back to Native engine.',
      );
      return NativeEngineAdapter(onStateChanged: onStateChanged);
    }

    // 3. Explicit Type Routing
    switch (type) {
      case VideoEngineType.vlc:
        return VlcEngineAdapter(onStateChanged: onStateChanged);
      case VideoEngineType.native:
        return NativeEngineAdapter(onStateChanged: onStateChanged);
      case VideoEngineType.youtube:
        return YouTubeEngineAdapter(onStateChanged: onStateChanged);
    }
  }
}
