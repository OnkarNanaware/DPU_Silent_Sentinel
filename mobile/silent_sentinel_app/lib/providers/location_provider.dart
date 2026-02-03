import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationProvider with ChangeNotifier {
  double? _latitude;
  double? _longitude;
  bool _isLocationEnabled = false;

  double? get latitude => _latitude;
  double? get longitude => _longitude;
  bool get isLocationEnabled => _isLocationEnabled;

  Future<void> initializeLocation() async {
    await requestLocationPermission();
    await getCurrentLocation();
  }

  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  Future<void> getCurrentLocation() async {
    try {
      final hasPermission = await Permission.location.isGranted;
      
      if (!hasPermission) {
        debugPrint('Location permission not granted');
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled');
        _isLocationEnabled = false;
        notifyListeners();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _latitude = position.latitude;
      _longitude = position.longitude;
      _isLocationEnabled = true;

      debugPrint('Location: $_latitude, $_longitude');
      notifyListeners();

      // TODO: Send location to ThingSpeak Channel B
      await _sendLocationToCloud();
    } catch (e) {
      debugPrint('Error getting location: $e');
      _isLocationEnabled = false;
      notifyListeners();
    }
  }

  Future<void> _sendLocationToCloud() async {
    // TODO: Implement ThingSpeak Channel B update
    // This will send GPS coordinates to a separate ThingSpeak channel
    // for the backend to fetch during emergency alerts
  }

  void startLocationTracking() {
    // Update location every 30 seconds
    Future.delayed(const Duration(seconds: 30), () {
      getCurrentLocation();
      startLocationTracking();
    });
  }
}
