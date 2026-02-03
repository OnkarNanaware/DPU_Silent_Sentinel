import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../utils/theme.dart';

class AegisButton extends StatefulWidget {
  const AegisButton({super.key});

  @override
  State<AegisButton> createState() => _AegisButtonState();
}

class _AegisButtonState extends State<AegisButton> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  double _pressProgress = 0.0;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onPressStart() {
    setState(() => _isPressed = true);
    _animateProgress();
  }

  void _onPressEnd() {
    setState(() {
      _isPressed = false;
      _pressProgress = 0.0;
    });
  }

  Future<void> _animateProgress() async {
    const duration = 3000; // 3 seconds
    const steps = 30;
    const stepDuration = duration ~/ steps;

    for (int i = 0; i < steps && _isPressed; i++) {
      await Future.delayed(const Duration(milliseconds: stepDuration));
      if (_isPressed) {
        setState(() => _pressProgress = (i + 1) / steps);
      }
    }

    if (_isPressed && _pressProgress >= 1.0) {
      _triggerPanicAlert();
    }
  }

  void _triggerPanicAlert() {
    final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
    sensorProvider.triggerPanicAlert();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: AppTheme.errorColor),
            SizedBox(width: 12),
            Text('Emergency Alert Sent'),
          ],
        ),
        content: const Text(
          'Your emergency contacts have been notified with your current location.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    setState(() {
      _isPressed = false;
      _pressProgress = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) => _onPressStart(),
      onLongPressEnd: (_) => _onPressEnd(),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentColor.withOpacity(
                    0.3 + (_pulseController.value * 0.3),
                  ),
                  blurRadius: 20 + (_pulseController.value * 20),
                  spreadRadius: 5 + (_pulseController.value * 5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Progress indicator
                if (_isPressed)
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: CircularProgressIndicator(
                      value: _pressProgress,
                      strokeWidth: 8,
                      backgroundColor: Colors.grey[300],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.accentColor,
                      ),
                    ),
                  ),
                
                // Main button
                Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.accentColor,
                        AppTheme.accentColor.withOpacity(0.8),
                      ],
                    ),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shield,
                        size: 60,
                        color: Colors.white,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'HOLD',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'FOR HELP',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
