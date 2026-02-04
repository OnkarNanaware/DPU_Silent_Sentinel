import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';

class SafetyTab extends StatefulWidget {
  const SafetyTab({super.key});

  @override
  State<SafetyTab> createState() => _SafetyTabState();
}

class _SafetyTabState extends State<SafetyTab> {
  bool _fallDetection = true;
  bool _autoEmergencyCall = true;
  bool _locationSharing = true;
  bool _womenSafetyMode = false;

  @override
  Widget build(BuildContext context) {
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
                  'Safety',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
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
      color: Color(0xFF1A1A1A),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: GlassTheme.wellnessEmerald.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              CupertinoIcons.shield_fill,
              color: GlassTheme.wellnessEmerald,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'All Systems Active',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You are protected',
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyToggles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Safety Features',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildToggleCard(
          'Fall Detection',
          'Auto-detect falls and alert contacts',
          _fallDetection,
          CupertinoIcons.person_crop_circle_badge_exclam,
          (value) => setState(() => _fallDetection = value),
        ),
        const SizedBox(height: 12),
        _buildToggleCard(
          'Auto Emergency Call',
          'Call emergency services automatically',
          _autoEmergencyCall,
          CupertinoIcons.phone_fill,
          (value) => setState(() => _autoEmergencyCall = value),
        ),
        const SizedBox(height: 12),
        _buildToggleCard(
          'Location Sharing',
          'Share real-time location with guardians',
          _locationSharing,
          CupertinoIcons.location_fill,
          (value) => setState(() => _locationSharing = value),
        ),
        const SizedBox(height: 12),
        _buildToggleCard(
          'Women Safety Mode',
          'Enhanced safety features for women',
          _womenSafetyMode,
          CupertinoIcons.shield_lefthalf_fill,
          (value) => setState(() => _womenSafetyMode = value),
        ),
      ],
    );
  }

  Widget _buildToggleCard(
    String title,
    String subtitle,
    bool value,
    IconData icon,
    Function(bool) onChanged,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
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
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.white60),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: GlassTheme.wellnessEmerald,
            activeTrackColor: GlassTheme.wellnessEmerald.withOpacity(0.5),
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
            const Text(
              'Emergency Contacts',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Add contact feature coming soon')),
                );
              },
              child: const Text('Add',
                  style: TextStyle(color: GlassTheme.medicalAzure)),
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
      color: Color(0xFF1A1A1A),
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
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(phone,
                    style: TextStyle(fontSize: 14, color: Colors.white60)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.phone_fill,
                color: GlassTheme.wellnessEmerald),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling $name...')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWomenSafety() {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Women Safety Suite - Coming Soon')),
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
                color: Colors.pink.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.shield_lefthalf_fill,
                color: Colors.pink,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Women Safety Suite',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Discreet SOS, Audio streaming, Fake call',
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

  Widget _buildSafetyHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        _buildHistoryItem(
          'System Check Completed',
          '2 hours ago',
          CupertinoIcons.checkmark_circle_fill,
          GlassTheme.wellnessEmerald,
        ),
        const SizedBox(height: 12),
        _buildHistoryItem(
          'Location Shared',
          '5 hours ago',
          CupertinoIcons.location_fill,
          GlassTheme.medicalAzure,
        ),
        const SizedBox(height: 12),
        _buildHistoryItem(
          'Emergency Test',
          'Yesterday',
          CupertinoIcons.exclamationmark_triangle_fill,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildHistoryItem(
      String title, String time, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: Color(0xFF1A1A1A),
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
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(time,
                    style: TextStyle(fontSize: 12, color: Colors.white60)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
