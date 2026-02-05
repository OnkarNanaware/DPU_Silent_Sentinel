import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../utils/glassmorphism_theme.dart';
import '../providers/sensor_provider.dart';
import '../providers/fall_detection_provider.dart';
import 'tabs/home_tab.dart';
import 'tabs/health_tab.dart';
import 'tabs/safety_tab.dart';
import 'tabs/activity_tab.dart';
import 'tabs/profile_tab.dart';

/// Main Navigation Screen with iOS-style Bottom Tab Bar
/// 5 Tabs: Home, Health, Safety, Activity, Profile
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    // Link SensorProvider with FallDetectionProvider for automatic fall detection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sensorProvider =
          Provider.of<SensorProvider>(context, listen: false);
      final fallProvider =
          Provider.of<FallDetectionProvider>(context, listen: false);
      sensorProvider.setFallDetectionProvider(fallProvider);

      debugPrint(
          '✅ Fall Detection linked to Sensor Provider - REALTIME MONITORING ACTIVE');
    });
  }

  final List<Widget> _tabs = const [
    HomeTab(),
    HealthTab(),
    SafetyTab(),
    ActivityTab(),
    ProfileTab(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: CupertinoIcons.house_fill,
      label: 'Home',
      activeColor: Color(0xFF5AC8FA),
    ),
    _NavItem(
      icon: CupertinoIcons.heart_fill,
      label: 'Health',
      activeColor: Color(0xFFFF2D55),
    ),
    _NavItem(
      icon: CupertinoIcons.shield_fill,
      label: 'Safety',
      activeColor: Color(0xFFFF9500),
    ),
    _NavItem(
      icon: CupertinoIcons.flame_fill,
      label: 'Activity',
      activeColor: Color(0xFF32D74B),
    ),
    _NavItem(
      icon: CupertinoIcons.person_fill,
      label: 'Profile',
      activeColor: Color(0xFF5856D6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: _buildGlassBottomNav(),
    );
  }

  Widget _buildGlassBottomNav() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withOpacity(0.8)
                : Colors.white.withOpacity(0.8),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                    _navItems.length,
                    (index) => _buildNavItem(index),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? item.activeColor.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 24,
              color: isActive ? item.activeColor : Colors.grey.withOpacity(0.6),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color:
                    isActive ? item.activeColor : Colors.grey.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final Color activeColor;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.activeColor,
  });
}
