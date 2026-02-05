// 🧪 QUICK FALL DETECTION TEST BUTTON
// Add this to your home_tab.dart

// STEP 1: Add this method near your other _build methods:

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
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            final fallProvider = Provider.of<FallDetectionProvider>(
              context,
              listen: false,
            );
            
            // Simulate a severe fall
            fallProvider.checkForFall(
              accelX: 0.5,
              accelY: 0.5,
              accelZ: 3.8,  // Very high Z acceleration
              accelMagnitude: 3.9,  // Above 3.0g threshold  
              heartRate: 140,  // Abnormally high
              spo2: 86,  // Low oxygen
            );
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('🚨 Fall test triggered!'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.lab_flask, size: 20),
              SizedBox(width: 8),
              Text(
                'TEST FALL DETECTION',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// STEP 2: Add this to your Column in the build method, 
// after _buildQuickActions(context):

const SizedBox(height: 20),
_buildFallTestButton(context),
const SizedBox(height: 20),

// That's it! Hot reload and you'll see the test button.
