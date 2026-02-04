import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/glassmorphism_theme.dart';

/// Health Score Ring Widget - Animated circular progress indicator
/// Displays overall health score with gradient fill
class HealthScoreRing extends StatefulWidget {
  final int score;
  final int maxScore;
  final double size;
  final double strokeWidth;

  const HealthScoreRing({
    super.key,
    required this.score,
    this.maxScore = 100,
    this.size = 200,
    this.strokeWidth = 20,
  });

  @override
  State<HealthScoreRing> createState() => _HealthScoreRingState();
}

class _HealthScoreRingState extends State<HealthScoreRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0,
      end: widget.score / widget.maxScore,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  @override
  void didUpdateWidget(HealthScoreRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _animation = Tween<double>(
        begin: oldWidget.score / widget.maxScore,
        end: widget.score / widget.maxScore,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getScoreColor() {
    final percentage = widget.score / widget.maxScore;
    if (percentage >= 0.8) return GlassTheme.wellnessEmerald;
    if (percentage >= 0.6) return GlassTheme.medicalAzure;
    if (percentage >= 0.4) return GlassTheme.warningOrange;
    return GlassTheme.safetyCrimson;
  }

  String _getScoreLabel() {
    final percentage = widget.score / widget.maxScore;
    if (percentage >= 0.8) return 'Excellent';
    if (percentage >= 0.6) return 'Good';
    if (percentage >= 0.4) return 'Fair';
    return 'Needs Attention';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background ring
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _RingPainter(
                  progress: 1.0,
                  strokeWidth: widget.strokeWidth,
                  color: Colors.grey.withOpacity(0.1),
                  isBackground: true,
                ),
              ),

              // Animated progress ring with gradient
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _RingPainter(
                  progress: _animation.value,
                  strokeWidth: widget.strokeWidth,
                  color: _getScoreColor(),
                  isBackground: false,
                ),
              ),

              // Center content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${widget.score}',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: widget.size * 0.25,
                          fontWeight: FontWeight.bold,
                          height: 1,
                        ),
                  ),
                  Text(
                    '/${widget.maxScore}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getScoreColor().withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getScoreLabel(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: _getScoreColor(),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;
  final bool isBackground;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.isBackground,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (isBackground) {
      paint.color = color;
      canvas.drawCircle(center, radius, paint);
    } else {
      // Create gradient shader
      final rect = Rect.fromCircle(center: center, radius: radius);
      paint.shader = LinearGradient(
        colors: [
          color,
          color.withOpacity(0.6),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);

      // Draw arc
      const startAngle = -math.pi / 2; // Start from top
      final sweepAngle = 2 * math.pi * progress;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      // Add glow effect
      if (progress > 0) {
        final glowPaint = Paint()
          ..strokeWidth = strokeWidth + 4
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..color = color.withOpacity(0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          startAngle,
          sweepAngle,
          false,
          glowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
