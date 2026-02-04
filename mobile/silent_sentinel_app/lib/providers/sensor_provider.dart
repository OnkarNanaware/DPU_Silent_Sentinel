import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

class SensorProvider with ChangeNotifier {
  // Connection status
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Sensor data
  double _heartRate = 0;
  double _spo2 = 0;
  double _accelX = 0;
  double _accelY = 0;
  double _accelZ = 0;
  bool _fallDetected = false;

  // Getters
  double get heartRate => _heartRate;
  double get spo2 => _spo2;
  double get oxygenSaturation => _spo2; // Alias for consistency with UI
  double get accelX => _accelX;
  double get accelY => _accelY;
  double get accelZ => _accelZ;
  bool get fallDetected => _fallDetected;

  // Historical data for charts
  final List<double> _heartRateHistory = [];
  final List<double> _spo2History = [];
  List<double> get heartRateHistory => _heartRateHistory;
  List<double> get spo2History => _spo2History;

  // API configuration
  final String _thingSpeakChannelId = '3249133';
  final String _thingSpeakReadApiKey = '75MHEVN29TC7MEUK';
  final String _backendUrl = 'http://10.97.31.243:5000';

  Timer? _monitoringTimer;

  void startMonitoring() {
    _monitoringTimer?.cancel();
    _monitoringTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => fetchSensorData(),
    );
    fetchSensorData(); // Fetch immediately
  }

  void stopMonitoring() {
    _monitoringTimer?.cancel();
  }

  Future<void> fetchSensorData() async {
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

        _isConnected = true;
        notifyListeners();
      } else {
        _isConnected = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching sensor data: $e');
      _isConnected = false;
      notifyListeners();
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

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    super.dispose();
  }
}
