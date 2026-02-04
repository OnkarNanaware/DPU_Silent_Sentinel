import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/activity_rings.dart';

class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              GlassTheme.wellnessEmerald.withOpacity(0.1),
              GlassTheme.medicalAzure.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Activity',
                    style:
                        TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                _buildActivityRings(),
                const SizedBox(height: 24),
                _buildActivityStats(),
                const SizedBox(height: 24),
                _buildStepTracker(),
                const SizedBox(height: 24),
                _buildWorkouts(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityRings() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const ActivityRingsWidget(
            moveProgress: 0.75,
            exerciseProgress: 0.60,
            standProgress: 0.85,
            size: 220,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildRingLegend('Move', '375/500', GlassTheme.safetyCrimson),
              _buildRingLegend('Exercise', '18/30', GlassTheme.wellnessEmerald),
              _buildRingLegend('Stand', '10/12', GlassTheme.medicalAzure),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRingLegend(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.black54)),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildActivityStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Today\'s Stats',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildStatCard('Calories', '245', 'kcal',
                    CupertinoIcons.flame_fill, Colors.orange)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildStatCard('Distance', '4.2', 'km',
                    CupertinoIcons.location_fill, Colors.blue)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _buildStatCard('Active', '45', 'min',
                    CupertinoIcons.timer_fill, Colors.green)),
            const SizedBox(width: 12),
            Expanded(
                child: _buildStatCard('Floors', '8', 'climbed',
                    CupertinoIcons.arrow_up_circle_fill, Colors.purple)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, String unit, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text('$label ($unit)',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildStepTracker() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Steps',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('5,234 / 10,000', style: TextStyle(color: Colors.black54)),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: 0.52,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(GlassTheme.wellnessEmerald),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 12),
          Text('52% of daily goal',
              style: TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildWorkouts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Workouts',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildWorkoutCard('Morning Walk', '25 min', '1.8 km',
            CupertinoIcons.person_fill, Colors.green),
        const SizedBox(height: 12),
        _buildWorkoutCard('Yoga Session', '30 min', '120 kcal',
            CupertinoIcons.person_fill, Colors.purple),
      ],
    );
  }

  Widget _buildWorkoutCard(String title, String duration, String detail,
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
                borderRadius: BorderRadius.circular(12)),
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
                const SizedBox(height: 4),
                Text('$duration • $detail',
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
