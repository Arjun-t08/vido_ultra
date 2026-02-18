import 'package:flutter_test/flutter_test.dart';
import 'package:vido_ultra/vido_ultra.dart';

void main() {
  group('MediaDetector Architecture', () {
    test('Should correctly identify YouTube URLs', () {
      final yt1 = MediaDetector.detect(
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      );
      final yt2 = MediaDetector.detect('https://youtu.be/8w4COJIniR4');

      expect(yt1.type, MediaSourceType.youtube);
      expect(yt2.type, MediaSourceType.youtube);
    });

    test('Should correctly identify Social Media URLs', () {
      final fb = MediaDetector.detect('https://www.facebook.com/reel/123');
      final ig = MediaDetector.detect('https://www.instagram.com/p/123');
      final tt = MediaDetector.detect('https://www.tiktok.com/@user/video/123');
      final x = MediaDetector.detect('https://x.com/status/123');

      expect(fb.type, MediaSourceType.facebook);
      expect(ig.type, MediaSourceType.instagram);
      expect(tt.type, MediaSourceType.tiktok);
      expect(x.type, MediaSourceType.twitter);
    });

    test('Should fallback correctly for unknown network links', () {
      final net = MediaDetector.detect('https://example.com/video.mp4');
      expect(net.type, MediaSourceType.network);
    });
  });

  group('VideoEngineFactory Routing', () {
    test('Should route YouTube link to YouTubeEngineAdapter', () {
      final adapter = VideoEngineFactory.createAdapter(
        type: VideoEngineType.native, // Requested native
        onStateChanged: () {},
        path: 'https://youtube.com/watch?v=123', // But provided YouTube path
      );

      expect(adapter.runtimeType.toString(), contains('YouTubeEngineAdapter'));
    });

    test('Should route Facebook link to SocialEngineAdapter', () {
      final adapter = VideoEngineFactory.createAdapter(
        type: VideoEngineType.vlc,
        onStateChanged: () {},
        path: 'https://facebook.com/video/123',
      );

      expect(adapter.runtimeType.toString(), contains('SocialEngineAdapter'));
    });
  });
}
