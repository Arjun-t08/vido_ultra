import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../models/video_source_advanced.dart';
import '../models/video_error.dart';
import '../models/video_event.dart';
import '../models/video_configuration.dart';
import '../interceptors/error_interceptor.dart';
import '../adapters/video_engine_adapter.dart';
import '../adapters/video_engine_factory.dart';
import '../managers/adaptive_quality_manager.dart';
import '../managers/preload_manager.dart';
import '../mixins/enterprise_features.dart'; // Restored
import '../utils/deep_link_parser.dart'; // Restored
import '../services/cast_service.dart'; // Restored
import '../utils/thumbnail_toolkit.dart'; // Added

/// Defines the supported video engine types in the Vido Ultra ecosystem.
enum VideoEngineType {
  /// High-performance engine based on VLC. Supports RTSP, RTMP, and advanced codecs.
  vlc,

  /// Lightweight engine based on the native platform player. Optimized for MP4 and HLS.
  native,

  /// Specialized engine for YouTube content.
  youtube,
}

/// The core orchestrator for video playback in the Vido Ultra system.
///
/// This controller implements the **Strategy Pattern** to switch between different
/// video engines at runtime while providing a stable, unified API to the user.
/// It also serves as a [ChangeNotifier] to signal state changes to the UI.
class UniversalVideoController extends ChangeNotifier {
  VideoEngineBase? _adapter;
  VideoSourceAdvanced? _videoSource;
  AdaptiveQualityManager? _qualityManager; // Added

  /// The global configuration settings for this controller.
  final VideoConfiguration config;

  VideoEngineType _engineType;
  String? _currentPath; // Added to track active media

  VideoError? _error;
  bool _isInitialized = false;
  bool _isSwitching = false;

  final StreamController<VideoEvent> _eventController =
      StreamController<VideoEvent>.broadcast();

  final StreamController<String> _qualityController = // Added
      StreamController<String>.broadcast();

  final StreamController<double> _downloadController = // Added
      StreamController<double>.broadcast();

  /// A stream of [VideoEvent]s that provides real-time analytics. // Modified comment
  Stream<VideoEvent> get eventStream => _eventController.stream;

  /// Subscribable stream for automatic or manual quality changes. // Added
  Stream<String> get onQualityChanged => _qualityController.stream;

  /// Subscribable stream for media download/buffer progress (0.0 to 1.0). // Added
  Stream<double> get onDownloadProgress => _downloadController.stream;

  /// Creates a new [UniversalVideoController] with an optional [config] and [engineType].
  UniversalVideoController({
    this.config = const VideoConfiguration(),
    VideoEngineType engineType = VideoEngineType.vlc,
  }) : _engineType = engineType;

  /// Returns the active [VideoEngineBase] adapter.
  VideoEngineBase? get adapter => _adapter;

  /// Returns the current error state, if any.
  VideoError? get error => _error;

  /// Whether the controller is fully initialized and ready for playback.
  /// Returns `false` while an engine switch is in progress.
  bool get isInitialized => _isInitialized && !_isSwitching;

  /// Whether the controller is currently transitioning between engines.
  bool get isSwitching => _isSwitching;

  /// The current media source being played.
  VideoSourceAdvanced? get videoSource => _videoSource;

  /// The type of the currently active video engine.
  VideoEngineType get engineType => _engineType;

  /// ENTERPRISE: Handles jumps to specific timestamps from deep links.
  void handleDeepLink(Uri uri) {
    final timestamp = DeepLinkParser.parseTimestamp(uri);
    if (timestamp != null) {
      seekTo(timestamp);
    }
  }

  /// Loads a media source from a given [path].
  ///
  /// You can optionally specify:
  /// - [resolutions]: A map of available quality levels.
  /// - [subtitles]: A list of external subtitle sources.
  /// - [engineType]: The engine to use for this specific media load.
  Future<void> loadMedia(
    String path, {
    Map<String, String>? resolutions,
    List<SubtitleSource>? subtitles,
    VideoEngineType? engineType,
    Uri? deepLink, // Optional initial deep link
  }) async {
    try {
      _isSwitching = true;
      _currentPath = path; // Store the new path
      _error = null;
      notifyListeners();

      if (engineType != null) {
        _engineType = engineType;
      }

      // Small delay for transition aesthetics
      await Future.delayed(const Duration(milliseconds: 300));
      await _adapter?.dispose();
      _qualityManager?.stopMonitoring(); // Added

      // CLEAN FACTORY CALL (Resolves DIP)
      // Pass the 'path' to allow the factory to auto-route specialty URLs (like YouTube)
      _adapter = VideoEngineFactory.createAdapter(
        type: _engineType,
        onStateChanged: _onAdapterStateChanged,
        path: path,
      );

      await _adapter!.initialize(path);

      // Initialize Adaptive Quality if resolutions are provided // Added block
      if (resolutions != null && resolutions.isNotEmpty) {
        _qualityManager = AdaptiveQualityManager(
          adapter: _adapter!,
          resolutions: resolutions,
          onQualitySwitchRequested: (newQuality) {
            _qualityController.add(newQuality);
            loadMedia(resolutions[newQuality]!, resolutions: resolutions);
          },
        );
        _qualityManager!.startMonitoring();
      }

      if (deepLink != null) {
        handleDeepLink(deepLink);
      }

      _isInitialized = true;
      _isSwitching = false;
      _eventController.add(VideoEvent(type: VideoEventType.ready));
      notifyListeners();
    } catch (e) {
      _isSwitching = false;
      _error = VideoErrorInterceptor.process(e);
      _eventController.add(VideoEvent(type: VideoEventType.error, data: e));
      notifyListeners();
    }
  }

  void _onAdapterStateChanged() {
    notifyListeners();
  }

  /// PRO-TIER: Pre-warms the next media source for zero-latency switching. // Added
  Future<void> preload(String url) async {
    await PreloadManager().warmUp(url);
  }

  /// PRO-TIER: Applies a GPU-accelerated shader filter to the video. // Added
  Future<void> applyShader(
    String shaderPath, {
    Map<String, double>? uniforms,
  }) async {
    await _adapter?.applyShader(shaderPath, uniforms: uniforms);
  }

  /// PRO-TIER: Configures DRM protection (Widevine/FairPlay). // Added
  Future<void> setDRM(DRMConfig config) async {
    await _adapter?.setDRMConfig(config);
  }

  /// ENTERPRISE: Manually updates bandwidth speed for ABR simulation.
  void setBandwidth(double mbps) {
    _qualityManager?.updateBandwidth(mbps);
  }

  /// ENTERPRISE: Enables 360/VR Panorama mode.
  Future<void> enablePanorama({double fov = 75.0}) async {
    if (_adapter is PanoramaCapable) {
      await (_adapter as PanoramaCapable).enablePanorama(fov: fov);
    }
  }

  /// ENTERPRISE: Starts casting and returns discovery stream.
  Stream<List<String>> startCastingDiscovery() {
    final service = CastService();
    service.startDiscovery();
    return service.discoveredDevices;
  }

  /// ENTERPRISE: Fetches a seek preview thumbnail.
  Future<MemoryImage?> getSeekThumbnail(Duration position) async {
    if (_adapter is ThumbnailPreviewCapable) {
      return await (_adapter as ThumbnailPreviewCapable).getThumbnailAt(
        position,
      );
    }
    return null;
  }

  /// ENTERPRISE: Automatically generates a thumbnail for the current video.
  Future<Uint8List?> generateThumbnail({Duration? at}) async {
    if (_currentPath == null) return null;
    return await ThumbnailToolkit.generateThumbnail(
      path: _currentPath!,
      position: at ?? const Duration(seconds: 1),
    );
  }

  // --- COMMON CONTROLS ---

  /// Starts or resumes playback on the active engine.
  Future<void> play() async => await _adapter?.play();

  /// Pauses playback on the active engine.
  Future<void> pause() async => await _adapter?.pause();

  /// Sets the playback speed (e.g., 1.0, 2.0).
  /// Support varies depending on the active engine.
  Future<void> setPlaybackSpeed(double speed) async =>
      await _adapter?.setPlaybackSpeed(speed);

  /// Seeks to a specific [position].
  Future<void> seekTo(Duration position) async =>
      await _adapter?.seekTo(position);

  /// Captures a snapshot (screenshot) of the current frame.
  ///
  /// Returns a [Uint8List] containing the JPEG/PNG data, or `null` if the
  /// engine does not support snapshots (e.g., the Native engine).
  Future<Uint8List?> captureFrame() async {
    if (_adapter is Snapshotable) {
      return await (_adapter as Snapshotable).takeSnapshot();
    }
    return null;
  }

  // --- TRACKS (Adapter delegated via ISP checks) ---

  /// Returns a map of available audio tracks (ID to Name).
  /// Only supported by engines that implement [Trackable] (e.g., VLC).
  Future<Map<int, String>> getAudioTracks() async {
    if (_adapter is Trackable) {
      return await (_adapter as Trackable).getAudioTracks();
    }
    return {};
  }

  /// Sets the active audio track by its [trackId].
  Future<void> setAudioTrack(int trackId) async {
    if (_adapter is Trackable) {
      await (_adapter as Trackable).setAudioTrack(trackId);
    }
  }

  /// Returns a map of available subtitle tracks (ID to Name).
  Future<Map<int, String>> getSubtitleTracks() async {
    if (_adapter is Trackable) {
      return await (_adapter as Trackable).getSubtitleTracks();
    }
    return {};
  }

  /// Sets the active subtitle track by its [trackId].
  Future<void> setSubtitleTrack(int trackId) async {
    if (_adapter is Trackable) {
      await (_adapter as Trackable).setSubtitleTrack(trackId);
    }
  }

  /// Disposes of the controller, closing any active streams and releasing
  /// adapter resources.
  @override
  void dispose() {
    _adapter?.dispose();
    _qualityManager?.stopMonitoring(); // Added
    _eventController.close();
    _qualityController.close(); // Added
    _downloadController.close(); // Added
    super.dispose();
  }
}
