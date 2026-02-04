import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;

/// Activity Provider - Manages all health and activity data
/// Handles: Steps, Activity Rings, Sleep, Breathing, Heart Health
class ActivityProvider with ChangeNotifier {
  // Activity Rings Data (Apple-style)
  double _moveProgress = 0.0; // 0.0 to 1.0
  double _exerciseProgress = 0.0;
  double _standProgress = 0.0;

  int _moveGoal = 500; // calories
  int _exerciseGoal = 30; // minutes
  int _standGoal = 12; // hours

  // Step Tracking
  int _stepCount = 0;
  int _stepGoal = 10000;
  double _distance = 0.0; // in km
  int _activeMinutes = 0;
  int _caloriesBurned = 0;

  // Sleep Data
  double _sleepHours = 0.0;
  double _deepSleepPercent = 0.0;
  double _lightSleepPercent = 0.0;
  double _remSleepPercent = 0.0;
  double _awakePercent = 0.0;
  int _sleepScore = 0;
  DateTime? _bedtime;
  DateTime? _wakeTime;

  // Breathing Data
  double _breathingRate = 0.0; // breaths per minute
  String _breathingPattern = 'Normal';
  List<double> _breathingHistory = [];

  // Heart Health
  double _heartRateVariability = 0.0; // HRV in ms
  double _restingHeartRate = 0.0;
  double _recoveryRate = 0.0;
  Map<String, int> _heartRateZones = {
    'rest': 0,
    'fatBurn': 0,
    'cardio': 0,
    'peak': 0,
  };

  // Hydration
  int _waterIntake = 0; // in ml
  int _waterGoal = 2000; // in ml

  // Medication
  List<Map<String, dynamic>> _medications = [];
  List<Map<String, dynamic>> _medicationSchedule = [];

  // Getters - Activity Rings
  double get moveProgress => _moveProgress;
  double get exerciseProgress => _exerciseProgress;
  double get standProgress => _standProgress;
  int get moveGoal => _moveGoal;
  int get exerciseGoal => _exerciseGoal;
  int get standGoal => _standGoal;
  int get moveCalories => (_moveProgress * _moveGoal).round();
  int get exerciseMinutes => (_exerciseProgress * _exerciseGoal).round();
  int get standHours => (_standProgress * _standGoal).round();

  // Getters - Steps
  int get stepCount => _stepCount;
  int get stepGoal => _stepGoal;
  double get distance => _distance;
  int get activeMinutes => _activeMinutes;
  int get caloriesBurned => _caloriesBurned;
  double get stepProgress => _stepCount / _stepGoal;

  // Getters - Sleep
  double get sleepHours => _sleepHours;
  double get deepSleepPercent => _deepSleepPercent;
  double get lightSleepPercent => _lightSleepPercent;
  double get remSleepPercent => _remSleepPercent;
  double get awakePercent => _awakePercent;
  int get sleepScore => _sleepScore;
  DateTime? get bedtime => _bedtime;
  DateTime? get wakeTime => _wakeTime;

  // Getters - Breathing
  double get breathingRate => _breathingRate;
  String get breathingPattern => _breathingPattern;
  List<double> get breathingHistory => _breathingHistory;

  // Getters - Heart Health
  double get heartRateVariability => _heartRateVariability;
  double get restingHeartRate => _restingHeartRate;
  double get recoveryRate => _recoveryRate;
  Map<String, int> get heartRateZones => _heartRateZones;

  // Getters - Hydration
  int get waterIntake => _waterIntake;
  int get waterGoal => _waterGoal;
  double get hydrationProgress => _waterIntake / _waterGoal;

  // Getters - Medication
  List<Map<String, dynamic>> get medications => _medications;
  List<Map<String, dynamic>> get medicationSchedule => _medicationSchedule;

  Timer? _updateTimer;

  ActivityProvider() {
    _initializeData();
    _startPeriodicUpdates();
  }

  void _initializeData() {
    // Initialize with sample data for demonstration
    _updateActivityRings();
    _updateStepData();
    _updateSleepData();
    _updateBreathingData();
    _updateHeartHealthData();
  }

  void _startPeriodicUpdates() {
    _updateTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _simulateDataUpdates();
    });
  }

  void _simulateDataUpdates() {
    // Simulate real-time data updates
    final random = math.Random();

    // Update steps (increment)
    _stepCount += random.nextInt(10);
    _distance = _stepCount * 0.0008; // ~0.8m per step
    _caloriesBurned = (_stepCount * 0.04).round();

    // Update breathing rate
    _breathingRate = 12 + random.nextDouble() * 8; // 12-20 bpm
    _breathingHistory.add(_breathingRate);
    if (_breathingHistory.length > 50) {
      _breathingHistory.removeAt(0);
    }

    // Update activity rings
    _updateActivityRings();

    notifyListeners();
  }

  void _updateActivityRings() {
    final random = math.Random();

    // Simulate progress (0.0 to 1.0)
    _moveProgress = math.min(1.0, _caloriesBurned / _moveGoal);
    _exerciseProgress = math.min(1.0, _activeMinutes / _exerciseGoal);
    _standProgress = math.min(1.0, (DateTime.now().hour / 12));
  }

  void _updateStepData() {
    final random = math.Random();
    _stepCount = 3500 + random.nextInt(2000);
    _activeMinutes = 15 + random.nextInt(20);
    _distance = _stepCount * 0.0008;
    _caloriesBurned = (_stepCount * 0.04).round();
  }

  void _updateSleepData() {
    final random = math.Random();
    _sleepHours = 6.5 + random.nextDouble() * 2;
    _deepSleepPercent = 15 + random.nextDouble() * 10;
    _lightSleepPercent = 45 + random.nextDouble() * 10;
    _remSleepPercent = 20 + random.nextDouble() * 10;
    _awakePercent =
        100 - _deepSleepPercent - _lightSleepPercent - _remSleepPercent;
    _sleepScore = (70 + random.nextInt(25)).clamp(0, 100);

    // Set bedtime and wake time
    final now = DateTime.now();
    _bedtime = DateTime(now.year, now.month, now.day - 1, 22, 30);
    _wakeTime = DateTime(now.year, now.month, now.day, 6, 45);
  }

  void _updateBreathingData() {
    final random = math.Random();
    _breathingRate = 14 + random.nextDouble() * 4;
    _breathingPattern = _breathingRate < 12
        ? 'Slow'
        : _breathingRate > 18
            ? 'Fast'
            : 'Normal';

    // Initialize breathing history
    for (int i = 0; i < 20; i++) {
      _breathingHistory.add(12 + random.nextDouble() * 8);
    }
  }

  void _updateHeartHealthData() {
    final random = math.Random();
    _heartRateVariability = 40 + random.nextDouble() * 40; // 40-80ms
    _restingHeartRate = 55 + random.nextDouble() * 15; // 55-70 bpm
    _recoveryRate = 15 + random.nextDouble() * 10; // 15-25 bpm drop

    _heartRateZones = {
      'rest': 120 + random.nextInt(60),
      'fatBurn': 80 + random.nextInt(40),
      'cardio': 45 + random.nextInt(30),
      'peak': 10 + random.nextInt(20),
    };
  }

  // Methods to update data
  void updateSteps(int steps) {
    _stepCount = steps;
    _distance = steps * 0.0008;
    _caloriesBurned = (steps * 0.04).round();
    _updateActivityRings();
    notifyListeners();
  }

  void addWaterIntake(int ml) {
    _waterIntake += ml;
    notifyListeners();
  }

  void resetWaterIntake() {
    _waterIntake = 0;
    notifyListeners();
  }

  void setActivityGoals({int? move, int? exercise, int? stand}) {
    if (move != null) _moveGoal = move;
    if (exercise != null) _exerciseGoal = exercise;
    if (stand != null) _standGoal = stand;
    notifyListeners();
  }

  void addMedication(Map<String, dynamic> medication) {
    _medications.add(medication);
    notifyListeners();
  }

  void removeMedication(int index) {
    if (index < _medications.length) {
      _medications.removeAt(index);
      notifyListeners();
    }
  }

  void scheduleMedication(Map<String, dynamic> schedule) {
    _medicationSchedule.add(schedule);
    notifyListeners();
  }

  void setSleepData({
    double? hours,
    double? deepPercent,
    double? lightPercent,
    double? remPercent,
    DateTime? bedtime,
    DateTime? wakeTime,
  }) {
    if (hours != null) _sleepHours = hours;
    if (deepPercent != null) _deepSleepPercent = deepPercent;
    if (lightPercent != null) _lightSleepPercent = lightPercent;
    if (remPercent != null) _remSleepPercent = remPercent;
    if (bedtime != null) _bedtime = bedtime;
    if (wakeTime != null) _wakeTime = wakeTime;

    // Recalculate awake percent
    _awakePercent =
        100 - _deepSleepPercent - _lightSleepPercent - _remSleepPercent;

    // Calculate sleep score
    _sleepScore = _calculateSleepScore();

    notifyListeners();
  }

  int _calculateSleepScore() {
    int score = 0;

    // Hours score (0-40 points)
    if (_sleepHours >= 7 && _sleepHours <= 9) {
      score += 40;
    } else if (_sleepHours >= 6 && _sleepHours < 7) {
      score += 30;
    } else if (_sleepHours >= 5 && _sleepHours < 6) {
      score += 20;
    } else {
      score += 10;
    }

    // Deep sleep score (0-30 points)
    if (_deepSleepPercent >= 15 && _deepSleepPercent <= 25) {
      score += 30;
    } else if (_deepSleepPercent >= 10) {
      score += 20;
    } else {
      score += 10;
    }

    // REM sleep score (0-30 points)
    if (_remSleepPercent >= 20 && _remSleepPercent <= 25) {
      score += 30;
    } else if (_remSleepPercent >= 15) {
      score += 20;
    } else {
      score += 10;
    }

    return score.clamp(0, 100);
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }
}
