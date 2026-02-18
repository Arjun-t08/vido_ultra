import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/universal_video_controller.dart';
import '../mixins/enterprise_features.dart';
import '../models/video_error.dart';

/// A high-performance, premium universal video player widget.
/// Now features Glassmorphism effects and smooth micro-animations.
class UniversalVideoPlayer extends StatelessWidget {
  final UniversalVideoController controller;
  final VideoErrorBuilder? errorBuilder;
  final Widget? placeholder;

  const UniversalVideoPlayer({
    super.key,
    required this.controller,
    this.errorBuilder,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<UniversalVideoController>.value(
      value: controller,
      child: Consumer<UniversalVideoController>(
        builder: (context, ctrl, child) {
          return AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.black12,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 600),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _buildStateContent(context, ctrl),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStateContent(
    BuildContext context,
    UniversalVideoController ctrl,
  ) {
    // 1. Error State
    if (ctrl.error != null) {
      return KeyedSubtree(
        key: const ValueKey('error'),
        child:
            errorBuilder?.call(context, ctrl.error!) ??
            _DefaultErrorWidget(error: ctrl.error!),
      );
    }

    // 2. Loading State
    if (!ctrl.isInitialized || ctrl.adapter == null) {
      return KeyedSubtree(
        key: const ValueKey('loading'),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (placeholder != null) placeholder!,
            const _GlassmorphismOverlay(
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.amber,
                  strokeWidth: 2,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 3. Player State with Visual FX and Enterprise Layers
    return KeyedSubtree(
      key: const ValueKey('player'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildEnterpriseLayer(
            context,
            ctrl,
            _buildVisualFX(
              context,
              ctrl.adapter!.buildPlayer(context, aspectRatio: 16 / 9),
            ),
          ),

          // Seek Preview Hook
          _SeekBarThumbnailOverlay(controller: ctrl),

          // ADVANCED OVERLAY SLOT SYSTEM
          ...ctrl.config.overlaySlots.entries.map((entry) {
            return entry.value;
          }),
        ],
      ),
    );
  }

  Widget _buildEnterpriseLayer(
    BuildContext context,
    UniversalVideoController ctrl,
    Widget child,
  ) {
    if (ctrl.adapter is PanoramaCapable) {
      return GestureDetector(
        onPanUpdate: (details) {
          (ctrl.adapter as PanoramaCapable).updateOrientation(
            details.delta.dy,
            details.delta.dx,
          );
        },
        child: child,
      );
    }
    return child;
  }

  Widget _buildVisualFX(BuildContext context, Widget child) {
    // In a real implementation, this would use FutureBuilder with FragmentProgram.load
    // For this demonstration, we provide the architectural hook.
    return child;
  }
}

class _SeekBarThumbnailOverlay extends StatelessWidget {
  final UniversalVideoController controller;

  const _SeekBarThumbnailOverlay({required this.controller});

  @override
  Widget build(BuildContext context) {
    // Architectural Hook: This would listen to seek-bar drag events
    // and call controller.getSeekThumbnail(position)
    return const SizedBox.shrink();
  }
}

class _GlassmorphismOverlay extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;

  const _GlassmorphismOverlay({
    required this.child,
    this.blur = 10.0,
    this.opacity = 0.1,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _DefaultErrorWidget extends StatelessWidget {
  final VideoError error;
  const _DefaultErrorWidget({required this.error});

  @override
  Widget build(BuildContext context) {
    return _GlassmorphismOverlay(
      blur: 20,
      opacity: 0.2,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: Colors.redAccent,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                error.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please check your connection or try another engine',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
