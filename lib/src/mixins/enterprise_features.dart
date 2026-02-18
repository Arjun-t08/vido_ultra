import 'package:flutter/material.dart';

/// Mixin for engines supporting 360°/VR Panorama playback.
mixin PanoramaCapable {
  /// Enables panorama mode and sets the initial field of view.
  Future<void> enablePanorama({double fov = 75.0});

  /// Updates the camera orientation in 360 space.
  void updateOrientation(double latitude, double longitude);
}

/// Mixin for engines supporting external casting (Chromecast, AirPlay).
mixin Castable {
  /// Starts discovery of casting devices.
  Stream<List<String>> discoverDevices();

  /// Connects to a specific device.
  Future<void> connectToDevice(String deviceId);

  /// Disconnects from the current casting device.
  Future<void> disconnect();
}

/// Mixin for engines supporting preview thumbnails for seeking.
mixin ThumbnailPreviewCapable {
  /// Fetches a preview thumbnail for a specific timestamp.
  Future<MemoryImage?> getThumbnailAt(Duration position);
}

/// Composite interface for the full Enterprise Suite.
abstract class EnterpriseEngine
    with PanoramaCapable, Castable, ThumbnailPreviewCapable {}
