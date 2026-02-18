/// A utility to parse deep-link URIs for video timestamps.
class DeepLinkParser {
  /// Extracts a [Duration] timestamp from a Uri (e.g., ?t=60s or ?t=3600).
  static Duration? parseTimestamp(Uri uri) {
    final t = uri.queryParameters['t'];
    if (t == null) return null;

    if (t.endsWith('s')) {
      final seconds = int.tryParse(t.substring(0, t.length - 1));
      return seconds != null ? Duration(seconds: seconds) : null;
    }

    final seconds = int.tryParse(t);
    return seconds != null ? Duration(seconds: seconds) : null;
  }
}
