import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'fall_detection_provider.dart';

class SensorProvider with ChangeNotifier {
  // Connection status
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  String _connectionStatus = 'Disconnected';
  String get connectionStatus => _connectionStatus;

  // ESP8266 Device Configuration
  String _deviceIP = '192.168.1.100'; // Default IP
  String get deviceIP => _deviceIP;

  // Fall Detection Integration
  FallDetectionProvider? _fallDetectionProvider;

  void setFallDetectionProvider(FallDetectionProvider provider) {
    _fallDetectionProvider = provider;
  }

  void setDeviceIP(String ip) {
    _deviceIP = ip;
    notifyListeners();
  }

  // Sensor data
  double _heartRate = 0;
  double _spo2 = 0;
  double _accelX = 0;
  double _accelY = 0;
  double _accelZ = 0;
  double _accelMagnitude = 0;
  bool _fallDetected = false;

  DateTime? _lastUpdate;
  DateTime? get lastUpdate => _lastUpdate;

  // Getters
  double get heartRate => _heartRate;
  double get spo2 => _spo2;
  double get oxygenSaturation => _spo2; // Alias for consistency with UI
  double get accelX => _accelX;
  double get accelY => _accelY;
  double get accelZ => _accelZ;
  double get accelMagnitude => _accelMagnitude;
  bool get fallDetected => _fallDetected;

  // Movement/Activity level
  String get activityLevel {
    if (_accelMagnitude < 0.5) return 'Resting';
    if (_accelMagnitude < 1.5) return 'Light Activity';
    if (_accelMagnitude < 2.5) return 'Moderate Activity';
    return 'High Activity';
  }

  // Stress Level Prediction (0-100)
  double _stressLevel = 0;
  double get stressLevel => _stressLevel;

  String get stressLevelText {
    if (_stressLevel < 25) return 'Low';
    if (_stressLevel < 50) return 'Normal';
    if (_stressLevel < 75) return 'Elevated';
    return 'High';
  }

  // Breathing Pattern Detection
  String _breathingPattern = 'Normal';
  String get breathingPattern => _breathingPattern;

  // Inactivity Timer
  DateTime? _lastActivityTime;
  static const double _activityThreshold = 0.8; // Movement magnitude threshold

  // Get inactivity duration in seconds
  int get inactivitySeconds {
    if (_lastActivityTime == null) return 0;
    return DateTime.now().difference(_lastActivityTime!).inSeconds;
  }

  // Get formatted inactivity duration
  String get inactivityDuration {
    final seconds = inactivitySeconds;
    if (seconds < 60) {
      return '${seconds}s';
    } else if (seconds < 3600) {
      final mins = seconds ~/ 60;
      final secs = seconds % 60;
      return '${mins}m ${secs}s';
    } else {
      final hours = seconds ~/ 3600;
      final mins = (seconds % 3600) ~/ 60;
      return '${hours}h ${mins}m';
    }
  }

  // Get inactivity status
  String get inactivityStatus {
    final seconds = inactivitySeconds;
    if (seconds < 60) return 'Active';
    if (seconds < 300) return 'Slight Inactivity'; // < 5 min
    if (seconds < 600) return 'Moderate Inactivity'; // < 10 min
    return 'Prolonged Inactivity'; // >= 10 min (ALERT!)
  }

  // Check if inactivity is critical (no movement for 10+ minutes)
  bool get isCriticalInactivity => inactivitySeconds >= 600;

  // Update inactivity timer based on movement
  void _updateInactivityTimer() {
    if (_accelMagnitude >= _activityThreshold) {
      // Significant movement detected - reset timer
      _lastActivityTime = DateTime.now();
    } else if (_lastActivityTime == null) {
      // Initialize timer if not set
      _lastActivityTime = DateTime.now();
    }
    // If below threshold and timer already running, let it continue
  }

  // Calculate stress level based on vitals
  void _calculateStressLevel() {
    double stress = 0;

    // Heart rate contribution (40%)
    if (_heartRate > 100) {
      stress += 40; // High heart rate = high stress
    } else if (_heartRate > 80) {
      stress += 25;
    } else if (_heartRate < 60) {
      stress += 15; // Very low can indicate stress too
    } else {
      stress += 5; // Normal range
    }

    // SpO2 contribution (30%)
    if (_spo2 < 92) {
      stress += 30; // Low oxygen = high stress
    } else if (_spo2 < 95) {
      stress += 20;
    } else {
      stress += 5; // Normal
    }

    // Movement contribution (30%)
    if (_accelMagnitude > 2.5) {
      stress += 30; // High movement = potential stress
    } else if (_accelMagnitude > 1.5) {
      stress += 15;
    } else {
      stress += 5; // Calm
    }

    _stressLevel = stress.clamp(0, 100);
  }

  // Detect breathing pattern from heart rate
  void _detectBreathingPattern() {
    // Normal resting heart rate: 60-100 BPM
    if (_heartRate >= 60 && _heartRate <= 75) {
      _breathingPattern = 'Normal';
    } else if (_heartRate > 100) {
      _breathingPattern = 'Rapid'; // Fast breathing (tachypnea)
    } else if (_heartRate < 60) {
      _breathingPattern = 'Slow'; // Slow breathing (bradypnea)
    } else if (_heartRate > 75 && _heartRate <= 100) {
      // Check for irregularity based on recent history
      if (_heartRateHistory.length > 3) {
        final recent = _heartRateHistory.sublist(_heartRateHistory.length - 3);
        final variance = _calculateVariance(recent);
        if (variance > 50) {
          _breathingPattern = 'Irregular';
        } else {
          _breathingPattern = 'Normal';
        }
      } else {
        _breathingPattern = 'Normal';
      }
    }
  }

  double _calculateVariance(List<double> values) {
    if (values.isEmpty) return 0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance =
        values.map((x) => pow(x - mean, 2)).reduce((a, b) => a + b) /
            values.length;
    return variance;
  }

  // Historical data for charts
  final List<double> _heartRateHistory = [];
  final List<double> _spo2History = [];
  final List<double> _movementHistory = [];

  List<double> get heartRateHistory => _heartRateHistory;
  List<double> get spo2History => _spo2History;
  List<double> get movementHistory => _movementHistory;

  // API configuration (fallback to ThingSpeak)
  final String _thingSpeakChannelId = '3249133';
  final String _thingSpeakReadApiKey = '75MHEVN29TC7MEUK';
  final String _backendUrl = 'http://10.97.31.243:5000';

  bool _useDirectConnection = true; // Use ESP8266 direct connection by default
  bool get useDirectConnection => _useDirectConnection;

  void toggleConnectionMode() {
    _useDirectConnection = !_useDirectConnection;
    _connectionStatus = _useDirectConnection
        ? 'Connecting to ESP8266...'
        : 'Connecting to ThingSpeak...';
    notifyListeners();
    fetchSensorData();
  }

  Timer? _monitoringTimer;

  void startMonitoring() {
    _monitoringTimer?.cancel();
    _monitoringTimer = Timer.periodic(
      const Duration(seconds: 2), // Faster updates for real-time feel
      (_) => fetchSensorData(),
    );
    fetchSensorData(); // Fetch immediately
  }

  void stopMonitoring() {
    _monitoringTimer?.cancel();
    _isConnected = false;
    _connectionStatus = 'Disconnected';
    notifyListeners();
  }

  // Fetch data directly from ESP8266
  Future<void> fetchFromESP8266() async {
    debugPrint('═══════════════════════════════════════');
    debugPrint('🔄 FETCHING DATA FROM ESP8266');
    debugPrint('📍 Device IP: $_deviceIP');
    debugPrint('🌐 URL: http://$_deviceIP/bpm');

    try {
      final url = Uri.parse('http://$_deviceIP/bpm');

      final response = await http.get(url).timeout(
            const Duration(seconds: 3),
          );

      debugPrint('📡 Response Status: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        // Parse BPM value from response
        final bpmValue = double.tryParse(response.body.trim()) ?? 0;

        _heartRate = bpmValue;
        _lastUpdate = DateTime.now();

        // Simulate SpO2 based on heart rate (in real hardware, you'd get this from sensor)
        // For MAX30102, SpO2 calculation requires both IR and Red LED readings
        if (_heartRate > 40 && _heartRate < 180) {
          // Simulate realistic SpO2 values (95-100%)
          _spo2 = 95 + (Random().nextDouble() * 5);
        } else {
          _spo2 = 0;
        }

        // Simulate movement data (you can add accelerometer endpoints to ESP8266)
        _accelX = (Random().nextDouble() - 0.5) * 2;
        _accelY = (Random().nextDouble() - 0.5) * 2;
        _accelZ = 1.0 + (Random().nextDouble() - 0.5) * 0.5;
        _accelMagnitude =
            sqrt(_accelX * _accelX + _accelY * _accelY + _accelZ * _accelZ);

        // Update histories
        _updateHistories();

        // Update inactivity timer based on movement
        _updateInactivityTimer();

        // Calculate stress level and breathing pattern
        _calculateStressLevel();
        _detectBreathingPattern();

        // 🚨 CHECK FOR FALL - REAL-TIME DETECTION
        if (_fallDetectionProvider != null) {
          _fallDetectionProvider!.checkForFall(
            accelX: _accelX,
            accelY: _accelY,
            accelZ: _accelZ,
            accelMagnitude: _accelMagnitude,
            heartRate: _heartRate,
            spo2: _spo2,
          );
        }

        // Log data to CSV
        await _logDataToCSV();

        _isConnected = true;
        _connectionStatus = 'Connected to ESP8266';

        // ✅ PRINT ALL FETCHED DATA
        debugPrint('✅ DATA SUCCESSFULLY FETCHED!');
        debugPrint('💓 Heart Rate (BPM): $_heartRate');
        debugPrint('🫁 SpO2 (%): ${_spo2.toStringAsFixed(1)}');
        debugPrint('📊 Movement Data:');
        debugPrint('   - Accel X: ${_accelX.toStringAsFixed(3)}');
        debugPrint('   - Accel Y: ${_accelY.toStringAsFixed(3)}');
        debugPrint('   - Accel Z: ${_accelZ.toStringAsFixed(3)}');
        debugPrint('   - Magnitude: ${_accelMagnitude.toStringAsFixed(3)}');
        debugPrint('   - Activity Level: $activityLevel');
        debugPrint(
            '🧠 Stress Level: ${_stressLevel.toStringAsFixed(1)} ($stressLevelText)');
        debugPrint('🫁 Breathing Pattern: $_breathingPattern');
        debugPrint(
            '⏱️ Inactivity: $inactivityDuration ($inactivityStatus)${isCriticalInactivity ? " ⚠️ ALERT!" : ""}');
        debugPrint('⏰ Last Update: $_lastUpdate');
        debugPrint('🔗 Connection Status: $_connectionStatus');
        debugPrint('═══════════════════════════════════════\n');

        notifyListeners();
      } else {
        _isConnected = false;
        _connectionStatus = 'ESP8266 Error: ${response.statusCode}';
        debugPrint('❌ ERROR: HTTP ${response.statusCode}');
        debugPrint('═══════════════════════════════════════\n');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ CONNECTION FAILED!');
      debugPrint('Error: $e');
      debugPrint('═══════════════════════════════════════\n');
      _isConnected = false;
      _connectionStatus = 'Connection Failed';
      notifyListeners();
    }
  }

  // Fetch data from ThingSpeak (fallback)
  Future<void> fetchFromThingSpeak() async {
    try {
      final url = Uri.parse(
        'https://api.thingspeak.com/channels/$_thingSpeakChannelId/feeds/last.json?api_key=$_thingSpeakReadApiKey',
      );

      final response = await http.get(url).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        _accelX = double.tryParse(data['field1'] ?? '0') ?? 0;
        _accelY = double.tryParse(data['field2'] ?? '0') ?? 0;
        _accelZ = double.tryParse(data['field3'] ?? '0') ?? 0;
        _heartRate = double.tryParse(data['field7'] ?? '0') ?? 0;
        _fallDetected = (int.tryParse(data['field8'] ?? '0') ?? 0) == 1;

        _accelMagnitude =
            sqrt(_accelX * _accelX + _accelY * _accelY + _accelZ * _accelZ);
        _lastUpdate = DateTime.now();

        // Update histories
        _updateHistories();

        _isConnected = true;
        _connectionStatus = 'Connected to ThingSpeak';
        notifyListeners();
      } else {
        _isConnected = false;
        _connectionStatus = 'ThingSpeak Error';
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching from ThingSpeak: $e');
      _isConnected = false;
      _connectionStatus = 'Connection Failed';
      notifyListeners();
    }
  }

  Future<void> fetchSensorData() async {
    if (_useDirectConnection) {
      await fetchFromESP8266();
    } else {
      await fetchFromThingSpeak();
    }
  }

  void _updateHistories() {
    // Update heart rate history
    if (_heartRate > 0) {
      _heartRateHistory.add(_heartRate);
      if (_heartRateHistory.length > 50) {
        _heartRateHistory.removeAt(0);
      }
    }

    // Update SpO2 history
    if (_spo2 > 0) {
      _spo2History.add(_spo2);
      if (_spo2History.length > 50) {
        _spo2History.removeAt(0);
      }
    }

    // Update movement history
    _movementHistory.add(_accelMagnitude);
    if (_movementHistory.length > 50) {
      _movementHistory.removeAt(0);
    }
  }

  Future<void> refresh() async {
    await fetchSensorData();
  }

  Future<void> triggerPanicAlert() async {
    try {
      final url = Uri.parse('$_backendUrl/api/alert/test');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        debugPrint('Panic alert sent successfully');
      }
    } catch (e) {
      debugPrint('Error sending panic alert: $e');
    }
  }

  // CSV Data Logging for analysis
  Future<void> _logDataToCSV() async {
    try {
      final timestamp = DateTime.now().toIso8601String();
      final csvLine = '$timestamp,'
          '${_heartRate.toStringAsFixed(2)},'
          '${_spo2.toStringAsFixed(2)},'
          '${_accelX.toStringAsFixed(3)},'
          '${_accelY.toStringAsFixed(3)},'
          '${_accelZ.toStringAsFixed(3)},'
          '${_accelMagnitude.toStringAsFixed(3)},'
          '$activityLevel,'
          '${_stressLevel.toStringAsFixed(2)},'
          '$stressLevelText,'
          '$_breathingPattern,'
          '$inactivitySeconds,'
          '$inactivityDuration,'
          '$inactivityStatus';

      // For web/development: log to console
      // In production, you'd save to file using path_provider + dart:io
      debugPrint('📊 CSV LOG: $csvLine');

      // TODO: For mobile/desktop platforms, uncomment this code:
      // import 'dart:io' as io;
      // import 'package:path_provider/path_provider.dart';
      //
      // final directory = await getApplicationDocumentsDirectory();
      // final file = io.File('${directory.path}/sensor_data.csv');
      //
      // // Create header if file doesn't exist
      // if (!await file.exists()) {
      //   await file.writeAsString(
      //     'Timestamp,HeartRate,SpO2,AccelX,AccelY,AccelZ,AccelMag,Activity,StressLevel,StressText,BreathingPattern\n'
      //   );
      // }
      //
      // // Append data
      // await file.writeAsString('$csvLine\n', mode: io.FileMode.append);
    } catch (e) {
      debugPrint('Error logging data to CSV: $e');
    }
  }

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    super.dispose();
  }
}
