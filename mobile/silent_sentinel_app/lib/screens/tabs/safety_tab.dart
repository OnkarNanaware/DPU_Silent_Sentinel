import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';

class SafetyTab extends StatelessWidget {
  const SafetyTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              GlassTheme.emergencyRed.withOpacity(0.1),
              GlassTheme.safetyCrimson.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Safety',
                    style:
                        TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                _buildSafetyStatus(),
                const SizedBox(height: 24),
                _buildSafetyToggles(),
                const SizedBox(height: 24),
                _buildEmergencyContacts(),
                const SizedBox(height: 24),
                _buildWomenSafety(),
                const SizedBox(height: 24),
                _buildSafetyHistory(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyStatus() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: GlassTheme.wellnessEmerald.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.shield_fill,
                color: GlassTheme.wellnessEmerald, size: 40),
          ),
          const SizedBox(height: 16),
          const Text('All Systems Active',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('You are protected',
              style: TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildSafetyToggles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Safety Features',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildToggleCard(
            'Fall Detection',
            'Auto-detect falls and alert contacts',
            true,
            CupertinoIcons.person_crop_circle_badge_exclam),
        const SizedBox(height: 12),
        _buildToggleCard(
            'Auto Emergency Call',
            'Call emergency services automatically',
            true,
            CupertinoIcons.phone_fill),
        const SizedBox(height: 12),
        _buildToggleCard(
            'Location Sharing',
            'Share real-time location with guardians',
            true,
            CupertinoIcons.location_fill),
        const SizedBox(height: 12),
        _buildToggleCard(
            'Women Safety Mode',
            'Enhanced safety features for women',
            false,
            CupertinoIcons.shield_lefthalf_fill),
      ],
    );
  }

  Widget _buildToggleCard(
      String title, String subtitle, bool value, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: GlassTheme.medicalAzure.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: GlassTheme.medicalAzure, size: 24),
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
                Text(subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (v) {},
            activeColor: GlassTheme.wellnessEmerald,
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyContacts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Emergency Contacts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () {},
              child: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildContactCard('Mom', '+1 234 567 8900',
            CupertinoIcons.person_circle_fill, Colors.pink),
        const SizedBox(height: 12),
        _buildContactCard('Dad', '+1 234 567 8901',
            CupertinoIcons.person_circle_fill, Colors.blue),
        const SizedBox(height: 12),
        _buildContactCard('Sister', '+1 234 567 8902',
            CupertinoIcons.person_circle_fill, Colors.purple),
      ],
    );
  }

  Widget _buildContactCard(
      String name, String phone, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(phone,
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.phone_fill,
                color: GlassTheme.wellnessEmerald),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildWomenSafety() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.pink.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(CupertinoIcons.shield_lefthalf_fill,
                color: Colors.pink, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Women Safety Suite',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Discreet SOS, Audio streaming, Fake call',
                    style: TextStyle(fontSize: 14, color: Colors.black54)),
              ],
            ),
          ),
          const Icon(CupertinoIcons.chevron_right, color: Colors.black38),
        ],
      ),
    );
  }

  Widget _buildSafetyHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Activity',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildHistoryItem('System Check Completed', '2 hours ago',
            CupertinoIcons.checkmark_circle_fill, GlassTheme.wellnessEmerald),
        const SizedBox(height: 12),
        _buildHistoryItem('Location Shared', '5 hours ago',
            CupertinoIcons.location_fill, GlassTheme.medicalAzure),
        const SizedBox(height: 12),
        _buildHistoryItem('Emergency Test', 'Yesterday',
            CupertinoIcons.exclamationmark_triangle_fill, Colors.orange),
      ],
    );
  }

  Widget _buildHistoryItem(
      String title, String time, IconData icon, Color color) {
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
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(time,
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
