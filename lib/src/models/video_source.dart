enum MediaSourceType {
  network,
  file,
  asset,
  rtsp,
  rtmp,
  youtube,
  facebook,
  instagram,
  tiktok,
  twitter,
  otherSocial,
}

enum VideoFormat { mp4, hls, dash, mkv, avi, other }

class VideoSource {
  final String path;
  final MediaSourceType type;
  final VideoFormat format;

  VideoSource({required this.path, required this.type, required this.format});

  @override
  String toString() => 'VideoSource(path: $path, type: $type, format: $format)';
}
