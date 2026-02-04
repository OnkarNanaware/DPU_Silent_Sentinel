import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/glassmorphism_theme.dart';

/// Apple-Style Activity Rings Widget
/// Three concentric rings: Move (Red), Exercise (Green), Stand (Blue)
class ActivityRingsWidget extends StatefulWidget {
  final double moveProgress; // 0.0 to 1.0
  final double exerciseProgress;
  final double standProgress;
  final double size;
  final double strokeWidth;
  final bool showLabels;

  const ActivityRingsWidget({
    super.key,
    required this.moveProgress,
    required this.exerciseProgress,
    required this.standProgress,
    this.size = 200,
    this.strokeWidth = 16,
    this.showLabels = false,
  });

  @override
  State<ActivityRingsWidget> createState() => _ActivityRingsWidgetState();
}

class _ActivityRingsWidgetState extends State<ActivityRingsWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _animationController.forward();
  }

  @override
  void didUpdateWidget(ActivityRingsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moveProgress != widget.moveProgress ||
        oldWidget.exerciseProgress != widget.exerciseProgress ||
        oldWidget.standProgress != widget.standProgress) {
      _animationController.forward(from: 0.8);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _ActivityRingsPainter(
            moveProgress: widget.moveProgress * _animation.value,
            exerciseProgress: widget.exerciseProgress * _animation.value,
            standProgress: widget.standProgress * _animation.value,
            strokeWidth: widget.strokeWidth,
          ),
        );
      },
    );
  }
}

class _ActivityRingsPainter extends CustomPainter {
  final double moveProgress;
  final double exerciseProgress;
  final double standProgress;
  final double strokeWidth;

  _ActivityRingsPainter({
    required this.moveProgress,
    required this.exerciseProgress,
    required this.standProgress,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final startAngle = -math.pi / 2; // Start from top

    // Ring radii (from outer to inner)
    final moveRadius = (size.width / 2) - (strokeWidth / 2);
    final exerciseRadius = moveRadius - strokeWidth - 8;
    final standRadius = exerciseRadius - strokeWidth - 8;

    // Background rings (track)
    _drawBackgroundRing(
        canvas, center, moveRadius, Colors.red.withOpacity(0.15));
    _drawBackgroundRing(
        canvas, center, exerciseRadius, Colors.green.withOpacity(0.15));
    _drawBackgroundRing(
        canvas, center, standRadius, Colors.blue.withOpacity(0.15));

    // Progress rings
    _drawProgressRing(
      canvas,
      center,
      moveRadius,
      startAngle,
      moveProgress,
      _getMoveGradient(),
    );

    _drawProgressRing(
      canvas,
      center,
      exerciseRadius,
      startAngle,
      exerciseProgress,
      _getExerciseGradient(),
    );

    _drawProgressRing(
      canvas,
      center,
      standRadius,
      startAngle,
      standProgress,
      _getStandGradient(),
    );
  }

  void _drawBackgroundRing(
      Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint);
  }

  void _drawProgressRing(
    Canvas canvas,
    Offset center,
    double radius,
    double startAngle,
    double progress,
    List<Color> gradientColors,
  ) {
    final sweepAngle = 2 * math.pi * progress;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final gradient = SweepGradient(
      colors: gradientColors,
      startAngle: startAngle,
      endAngle: startAngle + sweepAngle,
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle,
      false,
      paint,
    );

    // Draw glow effect if complete
    if (progress >= 1.0) {
      final glowPaint = Paint()
        ..color = gradientColors.first.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle,
        false,
        glowPaint,
      );
    }
  }

  List<Color> _getMoveGradient() {
    return [
      const Color(0xFFFF2D55), // Safety Crimson
      const Color(0xFFFF6B6B),
      const Color(0xFFFF2D55),
    ];
  }

  List<Color> _getExerciseGradient() {
    return [
      const Color(0xFF32D74B), // Wellness Emerald
      const Color(0xFF5FE37D),
      const Color(0xFF32D74B),
    ];
  }

  List<Color> _getStandGradient() {
    return [
      const Color(0xFF5AC8FA), // Medical Azure
      const Color(0xFF7DD3FC),
      const Color(0xFF5AC8FA),
    ];
  }

  @override
  bool shouldRepaint(_ActivityRingsPainter oldDelegate) {
    return oldDelegate.moveProgress != moveProgress ||
        oldDelegate.exerciseProgress != exerciseProgress ||
        oldDelegate.standProgress != standProgress;
  }
}

/// Activity Ring Summary Card
class ActivityRingSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String goal;
  final double progress;
  final Color color;
  final IconData icon;

  const ActivityRingSummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.goal,
    required this.progress,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),

          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.7),
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      value,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                    ),
                    Text(
                      ' / $goal',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.5),
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Progress indicator
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4,
                  backgroundColor: color.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
                Center(
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
