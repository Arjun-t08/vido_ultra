import 'package:flutter/material.dart';

class VideoError {
  final String message;
  final String? code;
  final dynamic originalError;

  VideoError({required this.message, this.code, this.originalError});

  @override
  String toString() => 'VideoError(message: $message, code: $code)';
}

typedef VideoErrorBuilder =
    Widget Function(BuildContext context, VideoError error);
