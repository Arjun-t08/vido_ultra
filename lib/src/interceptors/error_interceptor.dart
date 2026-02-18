import '../models/video_error.dart';

/// A utility class for intercepting and humanizing low-level engine errors.
class VideoErrorInterceptor {
  /// Transforms raw exceptions into developer-friendly [VideoError] objects.
  static VideoError process(dynamic error) {
    // Basic error mapping logic
    String message = 'An unexpected error occurred';
    String? code;

    if (error is String) {
      if (error.contains('404')) {
        message = 'Video not found (404)';
        code = '404';
      } else if (error.contains('unsupported')) {
        message = 'Video format not supported';
        code = 'UNSUPPORTED_FORMAT';
      }
    } else if (error != null) {
      message = error.toString();
    }

    return VideoError(message: message, code: code, originalError: error);
  }
}
