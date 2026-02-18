import 'package:flutter_test/flutter_test.dart';
import 'package:vido_ultra/vido_ultra.dart';
import 'package:flutter/widgets.dart';

void main() {
  group('VideoConfiguration', () {
    test('Should initialize with defaults', () {
      const config = VideoConfiguration();
      expect(config.hardwareAcceleration, HardwareAcceleration.automatic);
      expect(config.enableCaching, true);
      expect(config.enablePip, true);
      expect(config.enableBackgroundPersistence, false);
      expect(config.overlaySlots, isEmpty);
    });

    test('Should respect custom values', () {
      final config = VideoConfiguration(
        hardwareAcceleration: HardwareAcceleration.none,
        enableCaching: false,
        enablePip: false,
        enableBackgroundPersistence: true,
        overlaySlots: {'test': Container()},
      );

      expect(config.hardwareAcceleration, HardwareAcceleration.none);
      expect(config.enableCaching, false);
      expect(config.enablePip, false);
      expect(config.enableBackgroundPersistence, true);
      expect(config.overlaySlots.length, 1);
    });
  });

  group('VideoError', () {
    test('Should correct error type and message', () {
      final error = VideoError(code: '500', message: 'Network failed');
      expect(error.code, '500');
      expect(error.message, 'Network failed');
      expect(error.toString(), contains('Network failed'));
    });
  });

  group('VideoEvent', () {
    test('Should hold correct data', () {
      final event = VideoEvent(
        type: VideoEventType.bufferStart,
        data: {'progress': 0.5},
      );
      expect(event.type, VideoEventType.bufferStart);
      expect(event.data, {'progress': 0.5});
      expect(event.timestamp, isNotNull);
    });
  });
}
