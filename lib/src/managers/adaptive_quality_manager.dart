import 'dart:async';
import '../adapters/video_engine_adapter.dart';

/// Manages automatic quality switching based on network health.
class AdaptiveQualityManager {
  final VideoEngineBase adapter;
  final Map<String, String> resolutions;
  final Function(String) onQualitySwitchRequested;

  Timer? _monitorTimer;
  bool _isEnabled = true;
  double _currentBandwidthMbps = 50.0; // Default high bandwidth

  final StreamController<double> _bandwidthController =
      StreamController<double>.broadcast();

  AdaptiveQualityManager({
    required this.adapter,
    required this.resolutions,
    required this.onQualitySwitchRequested,
  });

  /// Stream of real-time bandwidth speed in Mbps.
  Stream<double> get onBandwidthChanged => _bandwidthController.stream;

  void startMonitoring() {
    _monitorTimer?.cancel();
    _monitorTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!_isEnabled) return;
      _checkBufferHealth();
      _checkBandwidth();
    });
  }

  void _checkBandwidth() {
    // In a real implementation, this would involve a speed test or native metrics.
    _bandwidthController.add(_currentBandwidthMbps);

    // If bandwidth drops below 2Mbps, request lower quality
    if (_currentBandwidthMbps < 2.0) {
      _requestLowerQuality();
    }
  }

  void updateBandwidth(double mbps) {
    _currentBandwidthMbps = mbps;
  }

  void stopMonitoring() {
    _monitorTimer?.cancel();
  }

  void _checkBufferHealth() {
    final health = adapter.bufferHealth;

    // If buffer falls below 5 seconds, request a lower quality if available
    if (health.inSeconds < 5) {
      _requestLowerQuality();
    }
  }

  void _requestLowerQuality() {
    // Basic logic: Find the "lowest" resolution alphabetically or by key naming
    // In a real pro-tier, we'd have numeric bitrate info.
    final sortedKeys = resolutions.keys.toList()..sort();
    if (sortedKeys.isNotEmpty) {
      onQualitySwitchRequested(sortedKeys.first);
    }
  }

  void setEnabled(bool enabled) => _isEnabled = enabled;
}
