import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/fall_detection_provider.dart';

/// Simple widget to test fall detection without needing to find the test button
/// Add this anywhere visible on your home screen temporarily
class QuickFallTest extends StatelessWidget {
  const QuickFallTest({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.orange.withOpacity(0.3),
      child: Column(
        children: [
          const Text(
            '🧪 QUICK FALL TEST',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              final fallProvider = Provider.of<FallDetectionProvider>(
                context,
                listen: false,
              );

              // Simulate fall
              fallProvider.checkForFall(
                accelX: 0.5,
                accelY: 0.5,
                accelZ: 3.8,
                accelMagnitude: 3.9,
                heartRate: 140,
                spo2: 86,
              );

              // Show confirmation
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Fall triggered! Grace period screen should appear...'),
                  backgroundColor: Colors.red,
                ),
              );

              // Navigate to fall detected screen manually if provider doesn't auto-navigate
              Navigator.pushNamed(context, '/fall-detected');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
            child: const Text(
              'TRIGGER FALL NOW',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
