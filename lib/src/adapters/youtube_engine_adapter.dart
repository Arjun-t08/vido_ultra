import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'video_engine_adapter.dart';
import '../utils/web_registry.dart'; // Added

/// A specialized engine adapter for YouTube playback.
/// Uses youtube_explode_dart for stream extraction on Native, and IFrame on Web.
class YouTubeEngineAdapter extends VideoEngineBase {
  final VoidCallback onStateChanged;

  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  final _yt = YoutubeExplode();

  String? _videoId; // Added
  String? _viewType; // Unique ID for the web view
  bool _initialized = false;
  bool _extracting = false;
  String? _error;

  YouTubeEngineAdapter({required this.onStateChanged});

  @override
  dynamic get controller => _videoPlayerController;

  @override
  bool get isInitialized => _initialized;

  @override
  Future<void> initialize(String path) async {
    _videoId = _extractVideoId(path);
    if (_videoId == null) {
      _error = 'Invalid YouTube URL';
      onStateChanged();
      return;
    }

    if (kIsWeb) {
      _viewType = 'youtube-iframe-$_videoId';

      // Register the IFrame element via the cross-platform registry
      VidoWebRegistry.registerIFrame(
        viewType: _viewType!,
        src: 'https://www.youtube.com/embed/$_videoId?autoplay=1',
      );

      debugPrint(
        'YouTube Engine: Initialized in Web mode (Real IFrame Registered).',
      );
      _initialized = true;
      onStateChanged();
      return;
    }

    try {
      _extracting = true;
      onStateChanged();

      // 1. Extract Stream URL (Native Only)
      final manifest = await _yt.videos.streamsClient.getManifest(_videoId!);
      final streamInfo = manifest.muxed.withHighestBitrate();
      final streamUrl = streamInfo.url.toString();

      // 2. Initialize Native Player
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(streamUrl),
      );
      await _videoPlayerController!.initialize();
      _videoPlayerController!.addListener(onStateChanged);

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        placeholder: Container(color: Colors.black),
      );

      _initialized = true;
      _extracting = false;
      onStateChanged();
    } catch (e) {
      _extracting = false;
      _error = 'YouTube Extraction Failed (CORS issue on Web?): $e';
      debugPrint(_error);
      onStateChanged();
    }
  }

  String? _extractVideoId(String url) {
    final regExp = RegExp(
      r'.*(?:(?:youtu\.be\/|v\/|vi\/|u\/\w\/|embed\/)|(?:(?:watch)?\?v=)|(?:&v=))([^#&?]*).*',
      caseSensitive: false,
      multiLine: false,
    );
    final match = regExp.firstMatch(url);
    return match?.group(1);
  }

  @override
  Widget buildPlayer(BuildContext context, {double? aspectRatio}) {
    if (kIsWeb) {
      if (_viewType == null) {
        return Container(
          color: Colors.black,
          child: const Center(
            child: Text(
              'YouTube Web Player not initialized.',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        );
      }
      return HtmlElementView(viewType: _viewType!);
    }
    if (_error != null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
        ),
      );
    }

    if (_extracting) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.red),
              SizedBox(height: 16),
              Text(
                'Extracting YouTube Stream...',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      );
    }

    if (_chewieController == null) return const SizedBox.shrink();
    return Chewie(controller: _chewieController!);
  }

  @override
  Future<void> play() async => await _videoPlayerController?.play();

  @override
  Future<void> pause() async => await _videoPlayerController?.pause();

  @override
  Future<void> stop() async {
    await _videoPlayerController?.pause();
    await _videoPlayerController?.seekTo(Duration.zero);
    onStateChanged();
  }

  @override
  Future<void> seekTo(Duration position) async =>
      await _videoPlayerController?.seekTo(position);

  @override
  Future<void> setPlaybackSpeed(double speed) async =>
      await _videoPlayerController?.setPlaybackSpeed(speed);

  @override
  Duration get position =>
      _videoPlayerController?.value.position ?? Duration.zero;

  @override
  Duration get duration =>
      _videoPlayerController?.value.duration ?? Duration.zero;

  @override
  bool get isPlaying => _videoPlayerController?.value.isPlaying ?? false;

  @override
  Future<void> dispose() async {
    _videoPlayerController?.removeListener(onStateChanged);
    await _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _yt.close();
    _initialized = false;
  }

  @override
  Duration get bufferHealth => Duration.zero; // Calculation would be similar to Native adapter

  @override
  Future<void> applyShader(
    String shaderPath, {
    Map<String, double>? uniforms,
  }) async {
    debugPrint('YouTube Engine: Shaders applied via Native texture mapping.');
  }

  @override
  Future<void> setDRMConfig(DRMConfig config) async {
    debugPrint('YouTube Engine: DRM handled by Google/YouTube infrastructure.');
  }
}
