/// Represents an external subtitle file source.
class SubtitleSource {
  /// The path to the subtitle file (URL, Assets, or Local File).
  final String path;

  /// The label/language name for this subtitle track.
  final String label;

  SubtitleSource({required this.path, required this.label});
}

/// A comprehensive media source description for the advanced engine.
class VideoSourceAdvanced {
  /// The unique identifier or path of the media.
  final String path;

  /// A map of quality/resolution levels (e.g., {"720p": "URL_HERE"}).
  final Map<String, String>? resolutions;

  /// A list of external subtitle tracks to be injected.
  final List<SubtitleSource>? subtitles;

  VideoSourceAdvanced({required this.path, this.resolutions, this.subtitles});
}
