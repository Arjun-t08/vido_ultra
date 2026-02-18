import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'video_engine_adapter.dart';
import '../utils/web_registry.dart'; // Added

/// A universal adapter for social media content (Facebook, Instagram, TikTok).
/// Handles content via architectural "Embed Hooks" for cross-platform compatibility.
class SocialEngineAdapter extends VideoEngineBase {
  final VoidCallback onStateChanged;
  String? _url;
  String? _viewType;
  bool _initialized = false;

  SocialEngineAdapter({required this.onStateChanged});

  @override
  dynamic get controller => null;

  @override
  bool get isInitialized => _initialized;

  @override
  Future<void> initialize(String path) async {
    _url = path;
    debugPrint('Social Engine: Initializing for $_url');

    if (kIsWeb) {
      final embedUrl = _getEmbedUrl(path);
      _viewType = 'social-embed-${path.hashCode}';

      // Register the IFrame element via the cross-platform registry
      VidoWebRegistry.registerIFrame(viewType: _viewType!, src: embedUrl);
    }

    // Architectural Hook: Determine embed URL or prepare WebView/IFrame controller
    await Future.delayed(const Duration(milliseconds: 500));
    _initialized = true;
    onStateChanged();
  }

  String _getEmbedUrl(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('facebook.com') || lower.contains('fb.watch')) {
      return 'https://www.facebook.com/plugins/video.php?href=${Uri.encodeComponent(url)}&show_text=0';
    } else if (lower.contains('instagram.com')) {
      // Basic IG embed conversion
      final cleanUrl = url.split('?').first;
      return '${cleanUrl.endsWith('/') ? cleanUrl : '$cleanUrl/'}embed';
    } else if (lower.contains('tiktok.com')) {
      // In a real app we'd parse the ID, but for this demo we use a generic embed bridge
      return url;
    } else if (lower.contains('twitter.com') || lower.contains('x.com')) {
      // Basic Twitter/X embed bridge
      return 'https://publish.twitter.com/oembed?url=${Uri.encodeComponent(url)}';
    }
    return url;
  }

  @override
  Widget buildPlayer(BuildContext context, {double? aspectRatio}) {
    if (kIsWeb && _viewType != null) {
      return HtmlElementView(viewType: _viewType!);
    }

    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.share_arrival_time_outlined,
              color: Colors.blueAccent,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Social Media Embed (Native Mock)',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Architectural Slot for: $_url\n\nOn Native, this would render a WebView or use a specialized SDK.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> seekTo(Duration position) async {}
  @override
  Future<void> setPlaybackSpeed(double speed) async {}

  @override
  Duration get position => Duration.zero;
  @override
  Duration get duration => Duration.zero;
  @override
  bool get isPlaying => false;

  @override
  Future<void> dispose() async {
    _initialized = false;
  }

  @override
  Duration get bufferHealth => Duration.zero;

  @override
  Future<void> applyShader(
    String shaderPath, {
    Map<String, double>? uniforms,
  }) async {}

  @override
  Future<void> setDRMConfig(DRMConfig config) async {}
}
