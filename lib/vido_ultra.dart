/// Vido Ultra: A high-performance, universal video wrapper engine for Flutter.
///
/// This package provides a unified API for multiple video engines (VLC, Native),
/// supporting advanced features like RTSP, RTMP, snapshots, and track selection.
/// Built with SOLID principles and architectural excellence.
library vido_ultra;

// Adapters
export 'src/adapters/video_engine_adapter.dart';
export 'src/adapters/video_engine_factory.dart';

// Controllers
export 'src/controllers/universal_video_controller.dart';

// Models
export 'src/models/video_source.dart';
export 'src/models/video_source_advanced.dart';
export 'src/models/video_configuration.dart';
export 'src/models/video_error.dart';
export 'src/models/video_event.dart';
export 'src/models/vlc_advanced_models.dart';

// Widgets
export 'src/widgets/universal_video_player.dart';

// Pro-Tier Managers
export 'src/managers/adaptive_quality_manager.dart';
export 'src/managers/preload_manager.dart';

// Enterprise Tier
export 'src/mixins/enterprise_features.dart';
export 'src/utils/deep_link_parser.dart';
export 'src/utils/thumbnail_toolkit.dart';

// Pro-Tier Services
export 'src/services/background_playback_service.dart';
export 'src/services/cast_service.dart';
export 'src/services/privacy_service.dart';
export 'src/interceptors/error_interceptor.dart';
export 'src/utils/media_detector.dart';
