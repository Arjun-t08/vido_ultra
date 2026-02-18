import 'package:flutter/material.dart';
import 'vlc_advanced_models.dart';

class VideoConfiguration {
  final HardwareAcceleration hardwareAcceleration;
  final bool enableCaching;

  /// Whether to enable Picture-in-Picture (PiP) transition.
  final bool enablePip;

  /// Whether to keep playback alive in a foreground service when minimized.
  final bool enableBackgroundPersistence;
  final Map<String, Widget> overlaySlots;

  const VideoConfiguration({
    this.hardwareAcceleration = HardwareAcceleration.automatic,
    this.enableCaching = true,
    this.enablePip = true,
    this.enableBackgroundPersistence = false,
    this.overlaySlots = const {},
  });
}
