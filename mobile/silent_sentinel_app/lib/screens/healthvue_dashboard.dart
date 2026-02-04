import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/health_score_ring.dart';

/// Screen 1: Home Dashboard - "HealthVue"
/// Premium iOS-inspired health dashboard with glassmorphism
class HealthVueDashboard extends StatefulWidget {
  const HealthVueDashboard({super.key});

  @override
  State<HealthVueDashboard> createState() => _HealthVueDashboardState();
}

class _HealthVueDashboardState extends State<HealthVueDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  int _calculateHealthScore(SensorProvider provider) {
    // Calculate weighted health score based on vitals
    int score = 0;

    // Heart Rate (30 points)
    final hr = provider.heartRate;
    if (hr >= 60 && hr <= 100) {
      score += 30;
    } else if (hr >= 50 && hr <= 110) {
      score += 20;
    } else {
      score += 10;
    }

    // SpO2 (30 points)
    final spo2 = provider.oxygenSaturation;
    if (spo2 >= 95) {
      score += 30;
    } else if (spo2 >= 90) {
      score += 20;
    } else {
      score += 10;
    }

    // Activity (20 points) - placeholder
    score += 15;

    // Sleep (20 points) - placeholder
    score += 15;

    return score.clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'HealthVue',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            iconSize: 28,
            onPressed: () {
              // Navigate to notifications
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<SensorProvider>(
        builder: (context, sensorProvider, child) {
          final healthScore = _calculateHealthScore(sensorProvider);

          return RefreshIndicator(
            onRefresh: () async {
              await sensorProvider.refresh();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Connection Status Indicator
                      _buildConnectionStatus(sensorProvider.isConnected),

                      const SizedBox(height: 24),

                      // Health Score Ring
                      _buildHealthScoreSection(healthScore),

                      const SizedBox(height: 32),

                      // Glass Pill Metrics
                      _buildQuickMetrics(sensorProvider),

                      const SizedBox(height: 32),

                      // Emergency SOS Button
                      _buildEmergencySOSButton(),

                      const SizedBox(height: 32),

                      // Quick Navigation Cards
                      _buildQuickNavigation(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConnectionStatus(bool isConnected) {
    return FadeTransition(
      opacity: _animationController,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderRadius: 12,
        color:
            isConnected ? GlassTheme.wellnessEmerald : GlassTheme.warningOrange,
        opacity: 0.15,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isConnected
                    ? GlassTheme.wellnessEmerald
                    : GlassTheme.warningOrange,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isConnected
                            ? GlassTheme.wellnessEmerald
                            : GlassTheme.warningOrange)
                        .withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isConnected ? 'Band Connected' : 'Band Disconnected',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isConnected
                        ? GlassTheme.wellnessEmerald
                        : GlassTheme.warningOrange,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthScoreSection(int score) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: Center(
          child: Column(
            children: [
              Text(
                'Your Health Score',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 20),
              HealthScoreRing(
                score: score,
                maxScore: 100,
                size: 220,
                strokeWidth: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickMetrics(SensorProvider provider) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.3),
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
            Text(
              'Today\'s Vitals',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                GlassPill(
                  icon: Icons.favorite_rounded,
                  label: 'Heart Rate',
                  value: '${provider.heartRate} BPM',
                  iconColor: GlassTheme.safetyCrimson,
                ),
                GlassPill(
                  icon: Icons.air_rounded,
                  label: 'SpO₂',
                  value: '${provider.oxygenSaturation}%',
                  iconColor: GlassTheme.medicalAzure,
                ),
                GlassPill(
                  icon: Icons.directions_walk_rounded,
                  label: 'Steps',
                  value: '8,432',
                  iconColor: GlassTheme.wellnessEmerald,
                ),
                GlassPill(
                  icon: Icons.bedtime_rounded,
                  label: 'Sleep',
                  value: '7h 30m',
                  iconColor: Color(0xFF5E5CE6),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencySOSButton() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOutCubic),
      )),
      child: FadeTransition(
        opacity: _animationController,
        child: GestureDetector(
          onLongPress: () {
            // Navigate to emergency screen
            Navigator.pushNamed(context, '/emergency');
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: GlassTheme.criticalGlassDecoration(
              color: GlassTheme.emergencyRed,
              borderRadius: 20,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: GlassTheme.emergencyRed.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.emergency_rounded,
                    color: GlassTheme.emergencyRed,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Emergency SOS',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: GlassTheme.emergencyRed,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Press & Hold for 3 seconds',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickNavigation() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.3),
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
              'Quick Access',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildNavCard(
                    icon: Icons.insights_rounded,
                    title: 'Health Insights',
                    color: GlassTheme.medicalAzure,
                    onTap: () {
                      Navigator.pushNamed(context, '/vital-flow');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNavCard(
                    icon: Icons.shield_rounded,
                    title: 'Safety Mode',
                    color: Color(0xFF5E5CE6),
                    onTap: () {
                      Navigator.pushNamed(context, '/guardian');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: color,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
