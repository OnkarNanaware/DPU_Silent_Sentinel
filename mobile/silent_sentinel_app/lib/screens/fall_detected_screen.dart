import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/fall_detection_provider.dart';
import '../utils/glassmorphism_theme.dart';
import '../widgets/glass_card.dart';

class FallDetectedScreen extends StatelessWidget {
  const FallDetectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false, // Prevent back button
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A0000), // Dark red
                Colors.black,
              ],
            ),
          ),
          child: SafeArea(
            child: Consumer<FallDetectionProvider>(
              builder: (context, fallProvider, child) {
                if (!fallProvider.gracePeriodActive) {
                  // Grace period ended, navigate back
                  Future.microtask(() => Navigator.of(context).pop());
                }

                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Pulsing Alert Icon
                        _buildPulsingAlert(),

                        const SizedBox(height: 40),

                        // Fall Detected Title
                        const Text(
                          'FALL DETECTED',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: GlassTheme.emergencyRed,
                            letterSpacing: 2,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        // Confidence Score
                        _buildConfidenceCard(fallProvider),

                        const SizedBox(height: 32),

                        // Countdown Timer
                        _buildCountdownTimer(fallProvider),

                        const SizedBox(height: 32),

                        // Are You OK? Text
                        const Text(
                          'Are you okay?',
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Tap "I\'m OK" if you\'re safe\nOtherwise, emergency alert will be sent',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white60,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 40),

                        // I'm OK Button
                        _buildOKButton(context, fallProvider),

                        const SizedBox(height: 16),

                        // Send Alert Now Button
                        _buildAlertNowButton(context, fallProvider),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPulsingAlert() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0.8, end: 1.2),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      builder: (context, double scale, child) {
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.emergencyRed.withOpacity(0.2),
              border: Border.all(
                color: GlassTheme.emergencyRed,
                width: 3,
              ),
            ),
            child: const Icon(
              CupertinoIcons.exclamationmark_triangle_fill,
              color: GlassTheme.emergencyRed,
              size: 60,
            ),
          ),
        );
      },
      onEnd: () {
        // Repeat animation
      },
    );
  }

  Widget _buildConfidenceCard(FallDetectionProvider provider) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: GlassTheme.emergencyRed.withOpacity(0.1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            CupertinoIcons.chart_bar_alt_fill,
            color: GlassTheme.emergencyRed,
            size: 20,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Fall Confidence',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white60,
                ),
              ),
              Text(
                '${provider.fallConfidence.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: GlassTheme.emergencyRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownTimer(FallDetectionProvider provider) {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: GlassTheme.emergencyRed,
          width: 8,
        ),
        color: Colors.black.withOpacity(0.3),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${provider.remainingSeconds}',
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
                color: GlassTheme.emergencyRed,
              ),
            ),
            const Text(
              'seconds',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOKButton(BuildContext context, FallDetectionProvider provider) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () {
          provider.confirmSafety();
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Glad you\'re safe! Alert cancelled.'),
              backgroundColor: GlassTheme.wellnessEmerald,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: GlassTheme.wellnessEmerald,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 8,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(CupertinoIcons.checkmark_circle_fill, size: 28),
            SizedBox(width: 12),
            Text(
              'I\'M OK',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertNowButton(
      BuildContext context, FallDetectionProvider provider) {
    return TextButton(
      onPressed: () {
        provider.confirmSafety(); // Stop grace period
        // TODO: Trigger emergency alert immediately
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🚨 Sending emergency alert now...'),
            backgroundColor: GlassTheme.emergencyRed,
          ),
        );
        Navigator.of(context).pop();
      },
      child: const Text(
        'Send Alert Now',
        style: TextStyle(
          fontSize: 16,
          color: Colors.white54,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
