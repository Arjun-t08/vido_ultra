import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'video_engine_adapter.dart';

class NativeEngineAdapter extends VideoEngineBase {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  final VoidCallback onStateChanged;

  NativeEngineAdapter({required this.onStateChanged});

  @override
  VideoPlayerController? get controller => _videoPlayerController;

  @override
  bool get isInitialized =>
      _videoPlayerController?.value.isInitialized ?? false;

  @override
  Future<void> initialize(String path) async {
    if (path.startsWith('assets/')) {
      _videoPlayerController = VideoPlayerController.asset(path);
    } else if (path.startsWith('http')) {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(path),
      );
    } else {
      // Local file
      // Note: In real app would need File(path)
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(path),
      );
    }

    await _videoPlayerController!.initialize();
    _videoPlayerController!.addListener(onStateChanged);

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      autoPlay: true,
      looping: false,
    );
  }

  @override
  Duration get bufferHealth {
    if (_videoPlayerController == null) return Duration.zero;
    final value = _videoPlayerController!.value;
    if (value.buffered.isEmpty) return Duration.zero;

    // Find the buffer range containing the current position
    final currentPos = value.position;
    for (final range in value.buffered) {
      if (range.start <= currentPos && range.end >= currentPos) {
        return range.end - currentPos;
      }
    }
    return Duration.zero;
  }

  @override
  Future<void> applyShader(
    String shaderPath, {
    Map<String, double>? uniforms,
  }) async {
    // Native engine can use FragmentProgram on the buildPlayer level
    debugPrint('Native Engine: Applying shader $shaderPath');
  }

  @override
  Future<void> setDRMConfig(DRMConfig config) async {
    // Native video_player supports DRM on some platforms (Widevine/FairPlay)
    debugPrint('Native Engine: Setting DRM config');
  }

  @override
  Future<void> play() async => await _videoPlayerController?.play();

  @override
  Future<void> pause() async => await _videoPlayerController?.pause();

  @override
  Future<void> stop() async {
    await _videoPlayerController?.pause();
    await _videoPlayerController?.seekTo(Duration.zero);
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
  Widget buildPlayer(BuildContext context, {double? aspectRatio}) {
    if (_chewieController == null) return const SizedBox.shrink();
    return Chewie(controller: _chewieController!);
  }

  @override
  Future<void> dispose() async {
    _videoPlayerController?.removeListener(onStateChanged);
    await _videoPlayerController?.dispose();
    _chewieController?.dispose();
  }
}
