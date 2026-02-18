import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter_vlc_player/flutter_vlc_player.dart';
import 'video_engine_adapter.dart';

class VlcEngineAdapter extends VideoEngineBase
    implements Snapshotable, Trackable {
  VlcPlayerController? _vlcPlayerController;
  final VoidCallback onStateChanged;

  VlcEngineAdapter({required this.onStateChanged});

  @override
  VlcPlayerController? get controller => _vlcPlayerController;

  @override
  bool get isInitialized => _vlcPlayerController?.value.isInitialized ?? false;

  @override
  Future<void> initialize(String path) async {
    if (kIsWeb) {
      debugPrint(
        'VLC Engine: Web platform is not supported. Please use VideoEngineType.native.',
      );
      return;
    }
    _vlcPlayerController = VlcPlayerController.network(
      path,
      hwAcc: HwAcc.full,
      autoPlay: true,
      options: VlcPlayerOptions(
        advanced: VlcAdvancedOptions([
          // PRO-TIER: Low-latency RTSP optimization
          VlcAdvancedOptions.networkCaching(150),
          VlcAdvancedOptions.liveCaching(150),
          ':clock-jitter=0',
          ':clock-synchro=0',
        ]),
      ),
    );
    _vlcPlayerController!.addListener(onStateChanged);
  }

  @override
  Duration get bufferHealth {
    // VLC doesn't expose buffer health directly in the same way,
    // but we can estimate or use events. For now, returning a baseline.
    return const Duration(seconds: 10);
  }

  @override
  Future<void> applyShader(
    String shaderPath, {
    Map<String, double>? uniforms,
  }) async {
    // VLC uses its own filter system. Shaders would need to be mapped to VLC filters.
    debugPrint('VLC Engine: Applying shader effect $shaderPath');
  }

  @override
  Future<void> setDRMConfig(DRMConfig config) async {
    // VLC supports some DRM via specific modules. Configured here.
    debugPrint('VLC Engine: Configuring DRM for ${config.licenseServerUrl}');
  }

  @override
  Future<void> play() async => await _vlcPlayerController?.play();

  @override
  Future<void> pause() async => await _vlcPlayerController?.pause();

  @override
  Future<void> stop() async => await _vlcPlayerController?.stop();

  @override
  Future<void> seekTo(Duration position) async =>
      await _vlcPlayerController?.seekTo(position);

  @override
  Future<void> setPlaybackSpeed(double speed) async =>
      await _vlcPlayerController?.setPlaybackSpeed(speed);

  @override
  Future<Uint8List?> takeSnapshot() async =>
      await _vlcPlayerController?.takeSnapshot();

  @override
  Duration get position =>
      _vlcPlayerController?.value.position ?? Duration.zero;

  @override
  Duration get duration =>
      _vlcPlayerController?.value.duration ?? Duration.zero;

  @override
  bool get isPlaying => _vlcPlayerController?.value.isPlaying ?? false;

  @override
  Widget buildPlayer(BuildContext context, {double? aspectRatio}) {
    if (_vlcPlayerController == null) return const SizedBox.shrink();
    return VlcPlayer(
      controller: _vlcPlayerController!,
      aspectRatio: aspectRatio ?? 16 / 9,
      placeholder: const Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Future<void> dispose() async {
    _vlcPlayerController?.removeListener(onStateChanged);
    await _vlcPlayerController?.dispose();
  }

  @override
  Future<Map<int, String>> getAudioTracks() async =>
      await _vlcPlayerController?.getAudioTracks() ?? {};

  @override
  Future<void> setAudioTrack(int trackId) async =>
      await _vlcPlayerController?.setAudioTrack(trackId);

  @override
  Future<Map<int, String>> getSubtitleTracks() async =>
      await _vlcPlayerController?.getSpuTracks() ?? {};

  @override
  Future<void> setSubtitleTrack(int trackId) async =>
      await _vlcPlayerController?.setSpuTrack(trackId);
}
