import '../models/video_source.dart';

class MediaDetector {
  static VideoSource detect(String path) {
    final type = _detectType(path);
    final format = _detectFormat(path);
    return VideoSource(path: path, type: type, format: format);
  }

  static MediaSourceType _detectType(String path) {
    final lowerPath = path.toLowerCase();
    if (lowerPath.contains('youtube.com/') || lowerPath.contains('youtu.be/')) {
      return MediaSourceType.youtube;
    } else if (lowerPath.contains('facebook.com/') ||
        lowerPath.contains('fb.watch/')) {
      return MediaSourceType.facebook;
    } else if (lowerPath.contains('instagram.com/')) {
      return MediaSourceType.instagram;
    } else if (lowerPath.contains('tiktok.com/')) {
      return MediaSourceType.tiktok;
    } else if (lowerPath.contains('twitter.com/') ||
        lowerPath.contains('x.com/')) {
      return MediaSourceType.twitter;
    }
    if (path.startsWith('rtsp://')) {
      return MediaSourceType.rtsp;
    } else if (path.startsWith('rtmp://')) {
      return MediaSourceType.rtmp;
    } else if (path.startsWith('http://') || path.startsWith('https://')) {
      return MediaSourceType.network;
    } else if (path.startsWith('assets/') || path.startsWith('package:')) {
      return MediaSourceType.asset;
    } else if (path.startsWith('file://')) {
      return MediaSourceType.file;
    } else {
      // Assuming local file if not network or asset
      return MediaSourceType.file;
    }
  }

  static VideoFormat _detectFormat(String path) {
    final lowerPath = path.toLowerCase();
    if (lowerPath.contains('.m3u8')) {
      return VideoFormat.hls;
    } else if (lowerPath.contains('.mpd')) {
      return VideoFormat.dash;
    } else if (lowerPath.contains('.mkv')) {
      return VideoFormat.mkv;
    } else if (lowerPath.contains('.avi')) {
      return VideoFormat.avi;
    } else if (lowerPath.contains('.mp4') || lowerPath.contains('.mov')) {
      return VideoFormat.mp4;
    } else {
      return VideoFormat.other;
    }
  }
}
