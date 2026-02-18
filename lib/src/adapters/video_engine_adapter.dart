import 'dart:typed_data';
import 'package:flutter/widgets.dart';

/// The foundational interface for all video engine implementations in Vido Ultra.
///
/// Every adapter (VLC, Native, ExoPlayer, etc.) must implement this base
/// to be compatible with the [UniversalVideoController].
abstract class VideoEngineBase {
  /// Returns the underlying engine controller (e.g., `VlcPlayerController`).
  dynamic get controller;

  /// Returns `true` if the engine is initialized and ready for commands.
  bool get isInitialized;

  /// Initializes the video engine with the media located at [path].
  Future<void> initialize(String path);

  /// Starts or resumes playback.
  Future<void> play();

  /// Pauses playback.
  Future<void> pause();

  /// Stops playback and releases internal player state.
  Future<void> stop();

  /// Seeks to a specific [position] in the media.
  Future<void> seekTo(Duration position);

  /// Adjusts the playback speed. Support for specific values depends on the engine.
  Future<void> setPlaybackSpeed(double speed);

  /// Returns the current playback position.
  Duration get position;

  /// Returns the total duration of the media.
  Duration get duration;

  /// Returns `true` if the engine is currently playing media.
  bool get isPlaying;

  /// Builds the [Widget] used to display the video output.
  ///
  /// The [aspectRatio] can be used to hint the desired proportions.
  Widget buildPlayer(BuildContext context, {double? aspectRatio});

  /// Returns the current buffer health (time remaining in buffer).
  Duration get bufferHealth;

  /// Applies a GPU shader filter to the video output.
  Future<void> applyShader(String shaderPath, {Map<String, double>? uniforms});

  /// Configures DRM (Digital Rights Management) for protected content.
  Future<void> setDRMConfig(DRMConfig config);

  /// Carefully disposes of the engine and its native resources.
  Future<void> dispose();
}

/// Configuration for Digital Rights Management (Widevine, FairPlay).
class DRMConfig {
  final String licenseServerUrl;
  final Map<String, String>? headers;
  final String? certificateUrl; // For FairPlay

  DRMConfig({
    required this.licenseServerUrl,
    this.headers,
    this.certificateUrl,
  });
}

/// Interface for engines that support capturing high-quality frame snapshots.
abstract class Snapshotable {
  /// Takes a snapshot/screenshot of the current video frame.
  /// Returns a byte array of the image数据.
  Future<Uint8List?> takeSnapshot();
}

/// Interface for engines that support advanced media track selection.
abstract class Trackable {
  /// Returns a map of available audio tracks, mapping ID to a human-readable name.
  Future<Map<int, String>> getAudioTracks();

  /// Switches the active audio track to the one identified by [trackId].
  Future<void> setAudioTrack(int trackId);

  /// Returns a map of available subtitle (SPU) tracks.
  Future<Map<int, String>> getSubtitleTracks();

  /// Switches the active subtitle track to the one identified by [trackId].
  Future<void> setSubtitleTrack(int trackId);
}

/// A convenience composite interface that combines playback, snapshots, and tracks.
///
/// Used for adapters that implement the complete feature set (like the VLC adapter).
abstract class VideoEngineAdapter extends VideoEngineBase
    implements Snapshotable, Trackable {}
