import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';
import '../../providers/activity_provider.dart';
import '../medication_screen.dart';
import '../caregiver_dashboard.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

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
              children: [
                _buildProfileHeader(),
                const SizedBox(height: 24),
                _buildHealthGoals(activityProvider),
                const SizedBox(height: 24),
                _buildMedications(context),
                const SizedBox(height: 24),
                _buildHydration(activityProvider),
                const SizedBox(height: 24),
                _buildSettings(context),
                const SizedBox(height: 24),
                _buildCaregiverSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      color: Color(0xFF1A1A1A),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [GlassTheme.medicalAzure, GlassTheme.wellnessEmerald],
              ),
            ),
            child: const Icon(CupertinoIcons.person_fill,
                size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            'John Doe',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'john.doe@email.com',
            style: TextStyle(fontSize: 14, color: Colors.white60),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildProfileStat('Age', '65'),
              _buildProfileStat('Height', '5\'10"'),
              _buildProfileStat('Weight', '75kg'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white60)),
      ],
    );
  }

  Widget _buildHealthGoals(ActivityProvider activity) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Health Goals',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildGoalCard(
          'Daily Steps',
          '10,000 steps',
          activity.stepCount / 10000,
          CupertinoIcons.flame_fill,
          GlassTheme.wellnessEmerald,
        ),
        const SizedBox(height: 12),
        _buildGoalCard(
          'Sleep Target',
          '8 hours',
          activity.sleepHours / 8,
          CupertinoIcons.moon_fill,
          Color(0xFF5856D6),
        ),
        const SizedBox(height: 12),
        _buildGoalCard(
          'Water Intake',
          '2L per day',
          activity.hydrationProgress,
          CupertinoIcons.drop_fill,
          GlassTheme.medicalAzure,
        ),
      ],
    );
  }

  Widget _buildGoalCard(String title, String target, double progress,
      IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      target,
                      style: TextStyle(fontSize: 12, color: Colors.white60),
                    ),
                  ],
                ),
              ),
              Text(
                '${(progress * 100).clamp(0, 100).toInt()}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _buildMedications(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Medications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MedicationScreen()),
                );
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildMedicationCard('Aspirin', '100mg', '8:00 AM', Colors.red, true),
        const SizedBox(height: 12),
        _buildMedicationCard(
            'Vitamin D', '1000 IU', '12:00 PM', Colors.orange, true),
      ],
    );
  }

  Widget _buildMedicationCard(
      String name, String dosage, String time, Color color, bool taken) {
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
            child: Icon(CupertinoIcons.capsule_fill, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$dosage • $time',
                  style: TextStyle(fontSize: 14, color: Colors.white60),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: taken
                  ? GlassTheme.wellnessEmerald.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              taken ? 'Taken' : 'Pending',
              style: TextStyle(
                color: taken ? GlassTheme.wellnessEmerald : Colors.white60,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHydration(ActivityProvider activity) {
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
                'Hydration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                '${(activity.hydrationProgress * 2).toStringAsFixed(1)}L / 2.0L',
                style: TextStyle(fontSize: 14, color: Colors.white60),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: activity.hydrationProgress,
            backgroundColor: Colors.grey.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(GlassTheme.medicalAzure),
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildWaterButton('250ml'),
              _buildWaterButton('500ml'),
              _buildWaterButton('750ml'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaterButton(String amount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: GlassTheme.medicalAzure.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        amount,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSettings(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildSettingItem(
            context, 'Account Settings', CupertinoIcons.person_circle),
        const SizedBox(height: 12),
        _buildSettingItem(context, 'Notifications', CupertinoIcons.bell_fill),
        const SizedBox(height: 12),
        _buildSettingItem(
            context, 'Privacy & Security', CupertinoIcons.lock_fill),
        const SizedBox(height: 12),
        _buildSettingItem(
            context, 'Device Settings', CupertinoIcons.device_phone_portrait),
      ],
    );
  }

  Widget _buildSettingItem(BuildContext context, String title, IconData icon) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title - Coming Soon')),
        );
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        color: Color(0xFF1A1A1A),
        child: Row(
          children: [
            Icon(icon, size: 24, color: Colors.white70),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            const Icon(CupertinoIcons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  Widget _buildCaregiverSection(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CaregiverDashboard()),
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
                color: GlassTheme.wellnessEmerald.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.person_2_fill,
                color: GlassTheme.wellnessEmerald,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Caregiver Dashboard',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage care and monitor patients',
                    style: TextStyle(fontSize: 14, color: Colors.white60),
                  ),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}
