import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/ios_login_screen.dart';
import 'screens/main_navigation.dart';
import 'screens/healthvue_dashboard.dart';
import 'screens/vital_flow_screen.dart';
import 'screens/guardian_mode_screen.dart';
import 'screens/fall_detection_alert_screen.dart';
import 'screens/fall_detected_screen.dart';
import 'screens/emergency_contacts_screen.dart';
import 'screens/sos_active_screen.dart';
import 'screens/realtime_monitor_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/sensor_provider.dart';
import 'providers/location_provider.dart';
import 'providers/activity_provider.dart';
import 'providers/fall_detection_provider.dart';
import 'utils/glassmorphism_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style for iOS-like appearance
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Firebase
  // TODO: Add Firebase configuration files before uncommenting
  // await Firebase.initializeApp();

  runApp(const SilentSentinelApp());
}

class SilentSentinelApp extends StatelessWidget {
  const SilentSentinelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SensorProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => ActivityProvider()),
        ChangeNotifierProvider(create: (_) => FallDetectionProvider()),
      ],
      child: MaterialApp(
        title: 'Silent Sentinel',
        debugShowCheckedModeBanner: false,
        theme: GlassTheme.lightTheme,
        darkTheme: GlassTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const IOSLoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/main': (context) => const MainNavigationScreen(),
          '/healthvue': (context) => const HealthVueDashboard(),
          '/vital-flow': (context) => const VitalFlowScreen(),
          '/guardian': (context) => const GuardianModeScreen(),
          '/fall-detection': (context) => const FallDetectionAlertScreen(),
          '/fall-detected': (context) => const FallDetectedScreen(),
          '/emergency-contacts': (context) => const EmergencyContactsScreen(),
          '/sos-active': (context) => const SOSActiveScreen(),
          '/realtime-monitor': (context) => const RealtimeMonitorScreen(),
        },
      ),
    );
  }
}