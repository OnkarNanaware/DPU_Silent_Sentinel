import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/activity_rings.dart';
import '../../providers/activity_provider.dart';

class ActivityTab extends StatelessWidget {
  const ActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    final activityProvider = Provider.of<ActivityProvider>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.black,
              Color(0xFF0A0A0A),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Activity',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                _buildActivityRings(activityProvider),
                const SizedBox(height: 24),
                _buildActivityStats(activityProvider),
                const SizedBox(height: 24),
                _buildStepTracker(activityProvider),
                const SizedBox(height: 24),
                _buildWorkouts(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityRings(ActivityProvider activity) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      color: Color(0xFF1A1A1A),
      child: Column(
        children: [
          ActivityRingsWidget(
            moveProgress: activity.moveProgress,
            exerciseProgress: activity.exerciseProgress,
            standProgress: activity.standProgress,
            size: 220,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildRingLegend(
                'Move',
                '${(activity.moveProgress * 500).toInt()}/500',
                GlassTheme.safetyCrimson,
              ),
              _buildRingLegend(
                'Exercise',
                '${(activity.exerciseProgress * 30).toInt()}/30',
                GlassTheme.wellnessEmerald,
              ),
              _buildRingLegend(
                'Stand',
                '${(activity.standProgress * 12).toInt()}/12',
                GlassTheme.medicalAzure,
              ),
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
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white60),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityStats(ActivityProvider activity) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Today\'s Stats',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Calories',
                '${(activity.moveProgress * 500 * 0.5).toInt()}',
                'kcal',
                CupertinoIcons.flame_fill,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Distance',
                '${(activity.stepCount * 0.0008).toStringAsFixed(1)}',
                'km',
                CupertinoIcons.location_fill,
                Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Active',
                '${(activity.exerciseProgress * 30).toInt()}',
                'min',
                CupertinoIcons.timer_fill,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Floors',
                '${(activity.stepCount / 650).toInt()}',
                'climbed',
                CupertinoIcons.arrow_up_circle_fill,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, String unit, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            '$label ($unit)',
            style: TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildStepTracker(ActivityProvider activity) {
    final progress = activity.stepCount / 10000;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: Color(0xFF1A1A1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Steps',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '${activity.stepCount} / 10,000',
                style: TextStyle(color: Colors.white60),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(GlassTheme.wellnessEmerald),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 12),
          Text(
            '${(progress * 100).clamp(0, 100).toInt()}% of daily goal',
            style: TextStyle(fontSize: 14, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkouts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Workouts',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildWorkoutCard(
          'Morning Walk',
          '25 min',
          '1.8 km',
          CupertinoIcons.person_fill,
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildWorkoutCard(
          'Yoga Session',
          '30 min',
          '120 kcal',
          CupertinoIcons.person_fill,
          Colors.purple,
        ),
      ],
    );
  }

  Widget _buildWorkoutCard(String title, String duration, String detail,
      IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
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
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$duration • $detail',
                  style: TextStyle(fontSize: 14, color: Colors.white60),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
