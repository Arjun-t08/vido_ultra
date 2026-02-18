import 'package:flutter/services.dart';

/// Manage background video playback and Picture-in-Picture (PiP) state.
class BackgroundPlaybackService {
  static const MethodChannel _channel = MethodChannel('vido_ultra/background');

  /// Enables a Foreground Service (Android) or Ambient Mode (iOS).
  Future<void> enablePersistence() async {
    // Architectural Hook: Call native side to start foreground service
    await _channel.invokeMethod('startService');
  }

  /// Swaps the player into Picture-in-Picture mode.
  Future<void> enterPiP() async {
    await _channel.invokeMethod('enterPiP');
  }

  /// Stops background persistence.
  Future<void> stop() async {
    await _channel.invokeMethod('stopService');
  }
}
