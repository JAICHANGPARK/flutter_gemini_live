import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Resolves whether the ambient Material or Cupertino theme uses dark mode.
bool resolveIsDarkBrightness(BuildContext context) {
  Brightness? brightness;
  try {
    brightness = Theme.of(context).brightness;
  } catch (_) { // coverage:ignore-line
    brightness = CupertinoTheme.maybeBrightnessOf(context); // coverage:ignore-line
  }
  return brightness == Brightness.dark;
}

/// Animated pulsing status dot shared by Material and Cupertino status badges.
class GeminiLivePulseDot extends StatefulWidget {
  /// Base dot and halo color.
  final Color color;

  /// Whether the halo pulse animation is active.
  final bool isPulsing;

  /// Creates a [GeminiLivePulseDot].
  const GeminiLivePulseDot({
    super.key,
    required this.color,
    required this.isPulsing,
  });

  @override
  State<GeminiLivePulseDot> createState() => _GeminiLivePulseDotState();
}

class _GeminiLivePulseDotState extends State<GeminiLivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.isPulsing) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(GeminiLivePulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPulsing && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isPulsing && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPulsing) {
      return Container(
        width: 7.0,
        height: 7.0,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final haloScale = 1.0 + (_controller.value * 0.9);
        final haloOpacity = (1.0 - _controller.value).clamp(0.0, 0.45);

        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: haloScale,
              child: Container(
                width: 7.0,
                height: 7.0,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: haloOpacity),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: Container(
        width: 7.0,
        height: 7.0,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
