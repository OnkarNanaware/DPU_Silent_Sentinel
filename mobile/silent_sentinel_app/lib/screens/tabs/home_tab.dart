import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/activity_provider.dart';
import '../breathing_screen.dart';
import '../sleep_screen.dart';
import '../medication_screen.dart';
import '../caregiver_dashboard.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final sensorProvider = Provider.of<SensorProvider>(context);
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
                _buildHeader(context),
                const SizedBox(height: 24),
                _buildHealthScore(context),
                const SizedBox(height: 20),
                _buildQuickVitals(context, sensorProvider, activityProvider),
                const SizedBox(height: 20),
                _buildEmergencySOS(context),
                const SizedBox(height: 20),
                _buildQuickActions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getGreeting(),
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            Text(
              'John Doe',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        GlassCard(
          padding: const EdgeInsets.all(12),
          borderRadius: 12,
          color: Color(0xFF1A1A1A),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new notifications')),
            );
          },
          child: const Icon(CupertinoIcons.bell_fill,
              size: 24, color: Colors.white),
        ),
      ],
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Widget _buildHealthScore(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/healthvue');
      },
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        color: Color(0xFF1A1A1A),
        child: Column(
          children: [
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: GlassTheme.wellnessEmerald,
                  width: 8,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '85',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Health Score',
                      style: TextStyle(fontSize: 14, color: Colors.white60),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Excellent Health',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: GlassTheme.wellnessEmerald,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to view detailed analysis',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickVitals(
      BuildContext context, SensorProvider sensor, ActivityProvider activity) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Vitals',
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
              child: _buildVitalCard(
                context,
                'Heart Rate',
                '${sensor.heartRate.toInt()}',
                'BPM',
                CupertinoIcons.heart_fill,
                GlassTheme.safetyCrimson,
                () => Navigator.pushNamed(context, '/vital-flow'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildVitalCard(
                context,
                'SpO₂',
                '${sensor.oxygenSaturation.toInt()}',
                '%',
                CupertinoIcons.wind,
                GlassTheme.medicalAzure,
                () => Navigator.pushNamed(context, '/vital-flow'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildVitalCard(
                context,
                'Steps',
                '${activity.stepCount}',
                'today',
                CupertinoIcons.flame_fill,
                GlassTheme.wellnessEmerald,
                () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildVitalCard(
                context,
                'Sleep',
                '${activity.sleepHours.toStringAsFixed(1)}',
                'hrs',
                CupertinoIcons.moon_fill,
                Color(0xFF5856D6),
                () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => SleepScreen())),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVitalCard(
    BuildContext context,
    String label,
    String value,
    String unit,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        color: Color(0xFF1A1A1A),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              unit,
              style: TextStyle(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencySOS(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        Navigator.pushNamed(context, '/sos-active');
      },
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Press & hold for 3 seconds to activate SOS'),
            duration: Duration(seconds: 2),
          ),
        );
      },
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        color: Color(0xFF1A1A1A),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: GlassTheme.emergencyRed.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                CupertinoIcons.exclamationmark_triangle_fill,
                color: GlassTheme.emergencyRed,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Emergency SOS',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Press & hold for 3 seconds',
                    style: TextStyle(fontSize: 14, color: Colors.white60),
                  ),
                ],
              ),
            ),
            Icon(CupertinoIcons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildActionCard(
          context,
          'Breathing Exercises',
          CupertinoIcons.wind,
          Colors.teal,
          () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => BreathingScreen())),
        ),
        const SizedBox(height: 12),
        _buildActionCard(
          context,
          'Medication Reminder',
          CupertinoIcons.capsule_fill,
          Color(0xFFFF9500),
          () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => MedicationScreen())),
        ),
        const SizedBox(height: 12),
        _buildActionCard(
          context,
          'Caregiver Dashboard',
          CupertinoIcons.person_2_fill,
          GlassTheme.wellnessEmerald,
          () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => CaregiverDashboard())),
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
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
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            Icon(CupertinoIcons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}
