import 'package:flutter/material.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

/// Screen 3: Safety Hub - "Guardian Mode"
/// Women's safety features and emergency contacts
class GuardianModeScreen extends StatefulWidget {
  const GuardianModeScreen({super.key});

  @override
  State<GuardianModeScreen> createState() => _GuardianModeScreenState();
}

class _GuardianModeScreenState extends State<GuardianModeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _fallDetectionEnabled = true;
  bool _autoCallEnabled = true;
  bool _locationSharingEnabled = true;

  final List<Map<String, dynamic>> _guardianContacts = [
    {
      'name': 'Mom',
      'phone': '+1 234 567 8900',
      'relation': 'Mother',
      'avatar': '👩',
    },
    {
      'name': 'Dad',
      'phone': '+1 234 567 8901',
      'relation': 'Father',
      'avatar': '👨',
    },
    {
      'name': 'Sister',
      'phone': '+1 234 567 8902',
      'relation': 'Sibling',
      'avatar': '👧',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Guardian Mode',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Safety Status Banner
                _buildSafetyStatusBanner(),

                const SizedBox(height: 24),

                // Safety Toggles
                _buildSafetyToggles(),

                const SizedBox(height: 24),

                // Guardian Contacts
                _buildGuardianContacts(),

                const SizedBox(height: 24),

                // Emergency Test Button
                _buildEmergencyTestButton(),

                const SizedBox(height: 24),

                // Safety History
                _buildSafetyHistory(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyStatusBanner() {
    return FadeTransition(
      opacity: _animationController,
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        color: GlassTheme.wellnessEmerald,
        opacity: 0.15,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: GlassTheme.wellnessEmerald.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: GlassTheme.wellnessEmerald,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Protection Active',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: GlassTheme.wellnessEmerald,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'All safety features enabled',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: GlassTheme.wellnessEmerald.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: GlassTheme.wellnessEmerald,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyToggles() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Safety Features',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildToggleCard(
              icon: Icons.accessibility_new_rounded,
              title: 'Fall Detection',
              subtitle: 'Auto-detect falls and send alerts',
              value: _fallDetectionEnabled,
              onChanged: (value) {
                setState(() {
                  _fallDetectionEnabled = value;
                });
              },
              color: GlassTheme.safetyCrimson,
            ),
            const SizedBox(height: 12),
            _buildToggleCard(
              icon: Icons.phone_in_talk_rounded,
              title: 'Auto Emergency Call',
              subtitle: 'Call guardians automatically',
              value: _autoCallEnabled,
              onChanged: (value) {
                setState(() {
                  _autoCallEnabled = value;
                });
              },
              color: GlassTheme.warningOrange,
            ),
            const SizedBox(height: 12),
            _buildToggleCard(
              icon: Icons.location_on_rounded,
              title: 'Location Sharing',
              subtitle: 'Share real-time location',
              value: _locationSharingEnabled,
              onChanged: (value) {
                setState(() {
                  _locationSharingEnabled = value;
                });
              },
              color: GlassTheme.medicalAzure,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }

  Widget _buildGuardianContacts() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Guardian Contacts',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_rounded),
                  color: GlassTheme.medicalAzure,
                  iconSize: 28,
                  onPressed: () {
                    // Add new contact
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._guardianContacts.map((contact) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildContactCard(contact),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(Map<String, dynamic> contact) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  GlassTheme.medicalAzure.withOpacity(0.3),
                  GlassTheme.medicalAzure.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                contact['avatar'],
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact['name'],
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  contact['relation'],
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  contact['phone'],
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: GlassTheme.medicalAzure,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.phone_rounded),
            color: GlassTheme.wellnessEmerald,
            onPressed: () {
              // Call contact
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyTestButton() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: GlassButton(
          text: 'Test Emergency System',
          icon: Icons.science_rounded,
          color: GlassTheme.warningOrange,
          onPressed: () {
            _showTestDialog();
          },
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildSafetyHistory() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.8, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activity',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildHistoryItem(
              icon: Icons.check_circle_rounded,
              title: 'System Check Passed',
              time: '2 hours ago',
              color: GlassTheme.wellnessEmerald,
            ),
            const SizedBox(height: 12),
            _buildHistoryItem(
              icon: Icons.location_on_rounded,
              title: 'Location Updated',
              time: '5 hours ago',
              color: GlassTheme.medicalAzure,
            ),
            const SizedBox(height: 12),
            _buildHistoryItem(
              icon: Icons.person_add_rounded,
              title: 'Guardian Added',
              time: '1 day ago',
              color: Color(0xFF5E5CE6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem({
    required IconData icon,
    required String title,
    required String time,
    required Color color,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showTestDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? GlassTheme.deepFrost
            : GlassTheme.frostWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Test Emergency System'),
        content: const Text(
          'This will send a test alert to all your guardian contacts. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Trigger test alert
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test alert sent to guardians'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Send Test'),
          ),
        ],
      ),
    );
  }
}
