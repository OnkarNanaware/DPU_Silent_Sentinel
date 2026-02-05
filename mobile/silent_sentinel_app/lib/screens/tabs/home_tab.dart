import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../utils/glassmorphism_theme.dart';
import '../../widgets/glass_card.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/activity_provider.dart';
import '../../providers/fall_detection_provider.dart';
import '../breathing_screen.dart';
import '../sleep_screen.dart';
import '../medication_screen.dart';
import '../emergency_contacts_screen.dart';
import '../caregiver_dashboard.dart';
import '../../widgets/quick_fall_test.dart';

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
                const QuickFallTest(), // TEMPORARY TEST WIDGET - REMOVE AFTER TESTING
                const SizedBox(height: 20),
                _buildHeader(context),
                const SizedBox(height: 24),
                _buildConnectionStatus(context, sensorProvider),
                const SizedBox(height: 16),
                _buildStressAndBreathingCard(context, sensorProvider),
                const SizedBox(height: 16),
                _buildInactivityTimerCard(context, sensorProvider),
                const SizedBox(height: 16),
                _buildFallDetectionCard(context),
                const SizedBox(height: 20),
                _buildHealthScore(context),
                const SizedBox(height: 20),
                _buildQuickVitals(context, sensorProvider, activityProvider),
                const SizedBox(height: 20),
                _buildEmergencySOS(context),
                const SizedBox(height: 20),
                _buildQuickActions(context),
                const SizedBox(height: 20),
                _buildFallTestButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Fall Detection Status Card
  Widget _buildFallDetectionCard(BuildContext context) {
    return Consumer<FallDetectionProvider>(
      builder: (context, fallProvider, child) {
        Color statusColor;
        IconData statusIcon;
        String statusText;

        if (fallProvider.fallDetected && fallProvider.gracePeriodActive) {
          statusColor = GlassTheme.emergencyRed;
          statusIcon = CupertinoIcons.exclamationmark_triangle_fill;
          statusText = 'FALL DETECTED!';
        } else if (fallProvider.fallDetected &&
            !fallProvider.gracePeriodActive) {
          statusColor = GlassTheme.warningOrange;
          statusIcon = CupertinoIcons.checkmark_shield_fill;
          statusText = 'Alert Sent';
        } else {
          statusColor = GlassTheme.wellnessEmerald;
          statusIcon = CupertinoIcons.shield_fill;
          statusText = 'Monitoring Active';
        }

        return GlassCard(
          padding: const EdgeInsets.all(20),
          color: const Color(0xFF1A1A1A),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor.withOpacity(0.2),
                    ),
                    child: Icon(
                      statusIcon,
                      color: statusColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              CupertinoIcons.waveform_path_ecg,
                              color: Colors.white70,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Fall Detection',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      CupertinoIcons.person_2_fill,
                      color: GlassTheme.medicalAzure,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EmergencyContactsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              if (fallProvider.fallDetected) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: statusColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Confidence:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white60,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${fallProvider.fallConfidence.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                      if (fallProvider.fallDetectedTime != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text(
                              'Time:',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white60,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatTime(fallProvider.fallDetectedTime!),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      fallProvider.emergencyContacts.isEmpty
                          ? '⚠️ No emergency contacts'
                          : '✅ ${fallProvider.emergencyContacts.length} contact(s) ready',
                      style: TextStyle(
                        fontSize: 12,
                        color: fallProvider.emergencyContacts.isEmpty
                            ? GlassTheme.warningOrange
                            : Colors.white60,
                      ),
                    ),
                  ),
                  if (fallProvider.gracePeriodActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: GlassTheme.emergencyRed,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${fallProvider.remainingSeconds}s',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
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

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  // Fall Detection Test Button
  Widget _buildFallTestButton(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF2A1A00),
      child: Column(
        children: [
          const Text(
            '🧪 Developer Testing',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white60,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final fallProvider = Provider.of<FallDetectionProvider>(
                  context,
                  listen: false,
                );

                // Simulate a severe fall
                fallProvider.checkForFall(
                  accelX: 0.5,
                  accelY: 0.5,
                  accelZ: 3.8, // Very high Z acceleration
                  accelMagnitude: 3.9, // Above 3.0g threshold
                  heartRate: 140, // Abnormally high
                  spo2: 86, // Low oxygen
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        '🚨 Fall test triggered! Check if grace period screen appears.'),
                    duration: Duration(seconds: 3),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                elevation: 4,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.lab_flask, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'TEST FALL DETECTION',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Simulates 87% confidence fall',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white38,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInactivityTimerCard(
      BuildContext context, SensorProvider provider) {
    Color statusColor;
    IconData statusIcon;

    if (provider.inactivitySeconds < 60) {
      statusColor = GlassTheme.wellnessEmerald;
      statusIcon = CupertinoIcons.checkmark_circle_fill;
    } else if (provider.inactivitySeconds < 300) {
      statusColor = Colors.yellow;
      statusIcon = CupertinoIcons.info_circle_fill;
    } else if (provider.inactivitySeconds < 600) {
      statusColor = GlassTheme.warningOrange;
      statusIcon = CupertinoIcons.exclamationmark_circle_fill;
    } else {
      statusColor = GlassTheme.safetyCrimson;
      statusIcon = CupertinoIcons.exclamationmark_triangle_fill;
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF1A1A1A),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              statusIcon,
              color: statusColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(CupertinoIcons.timer, color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    const Text(
                      'Inactivity Timer',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  provider.inactivityDuration,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  provider.inactivityStatus,
                  style: TextStyle(
                    fontSize: 13,
                    color: statusColor.withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (provider.isCriticalInactivity)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: GlassTheme.safetyCrimson.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: GlassTheme.safetyCrimson,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons.bell_fill,
                    color: GlassTheme.safetyCrimson,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'ALERT',
                    style: TextStyle(
                      color: GlassTheme.safetyCrimson,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStressAndBreathingCard(
      BuildContext context, SensorProvider provider) {
    Color stressColor;
    if (provider.stressLevel < 25) {
      stressColor = GlassTheme.wellnessEmerald;
    } else if (provider.stressLevel < 50) {
      stressColor = Colors.blue;
    } else if (provider.stressLevel < 75) {
      stressColor = GlassTheme.warningOrange;
    } else {
      stressColor = GlassTheme.safetyCrimson;
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF1A1A1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(CupertinoIcons.chart_bar_alt_fill,
                            color: stressColor, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Stress Level',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.stressLevelText,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: stressColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${provider.stressLevel.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 4,
                height: 60,
                color: Colors.white12,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(CupertinoIcons.wind,
                            color: GlassTheme.medicalAzure, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Breathing',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.breathingPattern,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: GlassTheme.medicalAzure,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pattern',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionStatus(BuildContext context, SensorProvider provider) {
    bool isConnected = provider.isConnected;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isConnected
              ? [
                  GlassTheme.wellnessEmerald.withOpacity(0.8),
                  GlassTheme.wellnessEmerald.withOpacity(0.4)
                ]
              : [
                  GlassTheme.safetyCrimson.withOpacity(0.8),
                  GlassTheme.safetyCrimson.withOpacity(0.4)
                ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            isConnected
                ? CupertinoIcons.checkmark_circle_fill
                : CupertinoIcons.exclamationmark_circle_fill,
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isConnected ? 'System Connected' : 'System Offline',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (!isConnected)
            GestureDetector(
              onTap: () => _showIPConfigDialog(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Connect',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showIPConfigDialog(BuildContext context) {
    final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
    final TextEditingController ipController = TextEditingController(
      text: sensorProvider.deviceIP,
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          title: const Text('Connect to Device',
              style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Enter ESP8266 IP Address:',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ipController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.black,
                  hintText: 'e.g. 192.168.1.100',
                  hintStyle: TextStyle(color: Colors.white30),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  const Text('Cancel', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () {
                final newIP = ipController.text.trim();
                if (newIP.isNotEmpty) {
                  sensorProvider.setDeviceIP(newIP);
                  sensorProvider.stopMonitoring();
                  sensorProvider.startMonitoring();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Connecting to $newIP...')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: GlassTheme.wellnessEmerald),
              child:
                  const Text('Connect', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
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
