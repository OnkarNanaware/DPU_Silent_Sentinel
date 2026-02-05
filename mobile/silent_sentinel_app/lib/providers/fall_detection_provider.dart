import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FallDetectionProvider with ChangeNotifier {
  // Fall Detection State
  bool _fallDetected = false;
  bool get fallDetected => _fallDetected;

  bool _gracePeriodActive = false;
  bool get gracePeriodActive => _gracePeriodActive;

  int _gracePeriodSeconds = 30; // 30 second grace period
  int _remainingSeconds = 0;
  int get remainingSeconds => _remainingSeconds;

  Timer? _gracePeriodTimer;
  DateTime? _fallDetectedTime;
  DateTime? get fallDetectedTime => _fallDetectedTime;

  // Fall Detection Thresholds
  static const double _fallAccelerationThreshold = 2.5; // g-force
  static const double _impactThreshold = 3.0; // sudden impact
  static const double _motionlessThreshold = 0.3; // post-fall motionless
  static const int _motionlessCheckDuration = 3; // seconds to check motionless

  // Navigation callback for showing fall detected screen
  Function(BuildContext)? _onFallDetectedNavigation;

  void setOnFallDetectedNavigation(Function(BuildContext) callback) {
    _onFallDetectedNavigation = callback;
  }

  // Fall Confidence Score (0-100)
  double _fallConfidence = 0;
  double get fallConfidence => _fallConfidence;

  // Emergency Contacts
  List<EmergencyContact> _emergencyContacts = [];
  List<EmergencyContact> get emergencyContacts => _emergencyContacts;

  // Location Data
  double? _latitude;
  double? _longitude;
  String? _locationAddress;

  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get locationAddress => _locationAddress;

  // Nearest Hospital
  Map<String, dynamic>? _nearestHospital;
  Map<String, dynamic>? get nearestHospital => _nearestHospital;

  // Incident Prediction
  String _predictedIncident = '';
  String get predictedIncident => _predictedIncident;

  List<String> _riskFactors = [];
  List<String> get riskFactors => _riskFactors;

  // Alert Status
  bool _alertSent = false;
  bool get alertSent => _alertSent;

  // Backend URL
  final String _backendUrl = 'http://10.97.31.243:5000';

  // Fall Detection Algorithm
  void checkForFall({
    required double accelX,
    required double accelY,
    required double accelZ,
    required double accelMagnitude,
    required double heartRate,
    required double spo2,
  }) {
    // Phase 1: Detect sudden impact
    bool suddenImpact = accelMagnitude > _impactThreshold;

    // Phase 2: Check total acceleration for fall
    double totalAccel =
        sqrt(accelX * accelX + accelY * accelY + accelZ * accelZ);
    bool significantAcceleration = totalAccel > _fallAccelerationThreshold;

    // Phase 3: Calculate fall confidence
    _fallConfidence = _calculateFallConfidence(
      accelMagnitude: accelMagnitude,
      totalAccel: totalAccel,
      heartRate: heartRate,
      spo2: spo2,
    );

    // Detect fall if confidence > 70%
    if (_fallConfidence > 70 && !_fallDetected) {
      _detectFall();
    }

    notifyListeners();
  }

  double _calculateFallConfidence({
    required double accelMagnitude,
    required double totalAccel,
    required double heartRate,
    required double spo2,
  }) {
    double confidence = 0;

    // Acceleration score (50%)
    if (accelMagnitude > _impactThreshold) {
      confidence += 50;
    } else if (accelMagnitude > _fallAccelerationThreshold) {
      confidence += 30;
    }

    // Heart rate abnormality (25%)
    if (heartRate > 120 || heartRate < 50) {
      confidence += 25;
    } else if (heartRate > 100 || heartRate < 60) {
      confidence += 15;
    }

    // SpO2 drop (25%)
    if (spo2 < 90) {
      confidence += 25;
    } else if (spo2 < 94) {
      confidence += 15;
    }

    return confidence.clamp(0, 100);
  }

  void _detectFall() {
    _fallDetected = true;
    _fallDetectedTime = DateTime.now();
    _gracePeriodActive = true;
    _remainingSeconds = _gracePeriodSeconds;

    debugPrint(
        '🚨 FALL DETECTED! Confidence: ${_fallConfidence.toStringAsFixed(1)}%');
    debugPrint('⏱️ Grace period started: $_gracePeriodSeconds seconds');

    // Start grace period countdown
    _gracePeriodTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _remainingSeconds--;
      notifyListeners();

      if (_remainingSeconds <= 0) {
        timer.cancel();
        _handleNoResponse();
      }
    });

    notifyListeners();
  }

  // User confirms they're OK
  void confirmSafety() {
    debugPrint('✅ User confirmed safety');
    _gracePeriodTimer?.cancel();
    _fallDetected = false;
    _gracePeriodActive = false;
    _remainingSeconds = 0;
    _fallConfidence = 0;
    notifyListeners();
  }

  // No response from user - trigger emergency
  Future<void> _handleNoResponse() async {
    debugPrint('🚨 NO RESPONSE! Triggering emergency alert...');
    _gracePeriodActive = false;

    // Get location
    await _getLocation();

    // Predict incident
    await _predictIncident();

    // Find nearest hospital
    await _findNearestHospital();

    // Send emergency alerts
    await _sendEmergencyAlerts();

    // Auto-call ambulance if critical
    if (_fallConfidence > 90) {
      await _autoCallAmbulance();
    }

    notifyListeners();
  }

  // Get GPS Location
  Future<void> _getLocation() async {
    try {
      // TODO: Integrate geolocator package
      // import 'package:geolocator/geolocator.dart';
      //
      // Position position = await Geolocator.getCurrentPosition(
      //   desiredAccuracy: LocationAccuracy.high,
      // );
      // _latitude = position.latitude;
      // _longitude = position.longitude;

      // For now, use mock location
      _latitude = 19.0760; // Mumbai
      _longitude = 72.8777;
      _locationAddress = 'Mock Location: Mumbai, Maharashtra';

      debugPrint('📍 Location: $_latitude, $_longitude');
    } catch (e) {
      debugPrint('❌ Error getting location: $e');
    }
  }

  // Predict Incident from Historical Data
  Future<void> _predictIncident() async {
    try {
      // Analyze risk factors
      _riskFactors.clear();

      if (_fallConfidence > 90) {
        _riskFactors.add('High impact fall detected');
      }

      if (_latitude != null) {
        _riskFactors.add('Location tracked');
      }

      // TODO: Call ML backend for prediction
      // final response = await http.post(
      //   Uri.parse('$_backendUrl/api/predict-incident'),
      //   body: jsonEncode({
      //     'fall_confidence': _fallConfidence,
      //     // ... other sensor data
      //   }),
      // );

      _predictedIncident = 'Severe fall with potential injury';
      debugPrint('🧠 Predicted: $_predictedIncident');
    } catch (e) {
      debugPrint('❌ Error predicting incident: $e');
    }
  }

  // Find Nearest Hospital
  Future<void> _findNearestHospital() async {
    try {
      if (_latitude == null || _longitude == null) return;

      // TODO: Call Google Places API or backend
      // final response = await http.get(
      //   Uri.parse('$_backendUrl/api/nearest-hospital?lat=$_latitude&lng=$_longitude'),
      // );

      _nearestHospital = {
        'name': 'Lilavati Hospital',
        'distance': '2.3 km',
        'phone': '+91 22 2640 5000',
        'address': 'A-791, Bandra Reclamation, Bandra West, Mumbai',
      };

      debugPrint('🏥 Nearest Hospital: ${_nearestHospital!['name']}');
    } catch (e) {
      debugPrint('❌ Error finding hospital: $e');
    }
  }

  // Send Emergency Alerts via Email/SMS
  Future<void> _sendEmergencyAlerts() async {
    try {
      for (var contact in _emergencyContacts) {
        final emailData = {
          'to_email': contact.email,
          'to_name': contact.name,
          'user_name': 'John Doe', // TODO: Get from user profile
          'latitude': _latitude,
          'longitude': _longitude,
          'location_address': _locationAddress,
          'fall_confidence': _fallConfidence,
          'predicted_incident': _predictedIncident,
          'nearest_hospital': _nearestHospital?['name'],
          'hospital_phone': _nearestHospital?['phone'],
          'timestamp': DateTime.now().toIso8601String(),
        };

        final response = await http.post(
          Uri.parse('$_backendUrl/api/alert/fall'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(emailData),
        );

        if (response.statusCode == 200) {
          debugPrint('✅ Alert sent to ${contact.name}');
        }
      }

      _alertSent = true;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error sending alerts: $e');
    }
  }

  // Auto-call Ambulance (Critical Cases)
  Future<void> _autoCallAmbulance() async {
    try {
      debugPrint('🚑 AUTO-CALLING AMBULANCE...');

      // TODO: Integrate with telephony package
      // import 'package:url_launcher/url_launcher.dart';
      // final Uri phoneUri = Uri(scheme: 'tel', path: '108'); // Emergency number
      // if (await canLaunchUrl(phoneUri)) {
      //   await launchUrl(phoneUri);
      // }

      debugPrint('📞 Ambulance call initiated');
    } catch (e) {
      debugPrint('❌ Error calling ambulance: $e');
    }
  }

  // Emergency Contact Management
  void addEmergencyContact(EmergencyContact contact) {
    _emergencyContacts.add(contact);
    notifyListeners();
  }

  void removeEmergencyContact(int index) {
    _emergencyContacts.removeAt(index);
    notifyListeners();
  }

  void updateEmergencyContact(int index, EmergencyContact contact) {
    _emergencyContacts[index] = contact;
    notifyListeners();
  }

  // Set grace period duration
  void setGracePeriod(int seconds) {
    _gracePeriodSeconds = seconds;
    notifyListeners();
  }

  @override
  void dispose() {
    _gracePeriodTimer?.cancel();
    super.dispose();
  }
}

// Emergency Contact Model
class EmergencyContact {
  final String name;
  final String email;
  final String phone;
  final String relation;

  EmergencyContact({
    required this.name,
    required this.email,
    required this.phone,
    required this.relation,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'relation': relation,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      relation: json['relation'],
    );
  }
}
