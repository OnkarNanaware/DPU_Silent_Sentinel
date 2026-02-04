import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:math' as math;
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _breathController;
  bool _isBreathing = false;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  void _toggleBreathing() {
    setState(() {
      _isBreathing = !_isBreathing;
      if (_isBreathing) {
        _breathController.repeat();
      } else {
        _breathController.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Breathing Analysis'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal.withOpacity(0.1),
              GlassTheme.medicalAzure.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildBreathingCircle(),
                const SizedBox(height: 32),
                _buildCurrentRate(),
                const SizedBox(height: 24),
                _buildBreathingPattern(),
                const SizedBox(height: 24),
                _buildGuidedExercise(),
                const SizedBox(height: 24),
                _buildHistory(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreathingCircle() {
    return AnimatedBuilder(
      animation: _breathController,
      builder: (context, child) {
        final scale = 1.0 + (_breathController.value * 0.5);
        return GlassCard(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.teal.withOpacity(0.6),
                        Colors.teal.withOpacity(0.2),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _breathController.value < 0.5 ? 'Inhale' : 'Exhale',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _toggleBreathing,
                icon: Icon(_isBreathing
                    ? CupertinoIcons.pause_fill
                    : CupertinoIcons.play_fill),
                label: Text(_isBreathing ? 'Stop' : 'Start Exercise'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurrentRate() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildRateStat('Current', '16', 'BPM', Colors.teal),
          _buildRateStat('Average', '15', 'BPM', Colors.blue),
          _buildRateStat('Status', 'Normal', '', GlassTheme.wellnessEmerald),
        ],
      ),
    );
  }

  Widget _buildRateStat(String label, String value, String unit, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 8),
        Text(value,
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: color)),
        if (unit.isNotEmpty)
          Text(unit, style: TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }

  Widget _buildBreathingPattern() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Breathing Pattern',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: CustomPaint(
              painter: _WaveformPainter(),
              size: const Size(double.infinity, 100),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidedExercise() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Guided Exercises',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildExerciseCard('4-7-8 Breathing', '5 min', 'Relaxation',
            CupertinoIcons.moon_fill, Colors.indigo),
        const SizedBox(height: 12),
        _buildExerciseCard('Box Breathing', '10 min', 'Focus',
            CupertinoIcons.square_fill, Colors.teal),
        const SizedBox(height: 12),
        _buildExerciseCard('Deep Breathing', '3 min', 'Stress Relief',
            CupertinoIcons.wind, Colors.blue),
      ],
    );
  }

  Widget _buildExerciseCard(String title, String duration, String benefit,
      IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                Text('$duration • $benefit',
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.play_circle_fill,
              color: Colors.teal, size: 32),
        ],
      ),
    );
  }

  Widget _buildHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Sessions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildHistoryItem('Morning Session', '16 BPM', '2 hours ago',
            GlassTheme.wellnessEmerald),
        const SizedBox(height: 12),
        _buildHistoryItem(
            'Evening Session', '15 BPM', 'Yesterday', Colors.blue),
      ],
    );
  }

  Widget _buildHistoryItem(
      String title, String rate, String time, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(CupertinoIcons.checkmark, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                Text('$rate • $time',
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.teal
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height / 2);

    for (double x = 0; x < size.width; x += 5) {
      final y = size.height / 2 + math.sin(x / 20) * 30;
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
