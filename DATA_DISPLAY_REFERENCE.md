# 📍 DATA DISPLAY LOCATIONS - QUICK REFERENCE

## Where ESP8266 Data Appears in Your Flutter App

### 🔴 Heart Rate (BPM)

| Screen | File | Line | Code |
|--------|------|------|------|
| **HealthVue Dashboard** | `healthvue_dashboard.dart` | 251 | `'${provider.heartRate} BPM'` |
| **VitalFlow Screen** | `vital_flow_screen.dart` | 179 | `'${provider.heartRate} BPM'` |
| **Real-Time Monitor** | `realtime_monitor_screen.dart` | 438 | `provider.heartRate.toStringAsFixed(0)` |

### 🫁 SpO2 (Blood Oxygen %)

| Screen | File | Line | Code |
|--------|------|------|------|
| **HealthVue Dashboard** | `healthvue_dashboard.dart` | 257 | `'${provider.oxygenSaturation}%'` |
| **VitalFlow Screen** | `vital_flow_screen.dart` | 252 | `'${provider.oxygenSaturation}%'` |
| **Real-Time Monitor** | `realtime_monitor_screen.dart` | 555 | `spo2Value.toStringAsFixed(1)` |

### 📊 Movement/Activity

| Screen | File | Line | Code |
|--------|------|------|------|
| **Real-Time Monitor** | `realtime_monitor_screen.dart` | 639 | `provider.activityLevel` |
| **Real-Time Monitor** | `realtime_monitor_screen.dart` | 646 | `provider.accelMagnitude.toStringAsFixed(2)` |

### 🔗 Connection Status

| Screen | File | Line | Code |
|--------|------|------|------|
| **HealthVue Dashboard** | `healthvue_dashboard.dart` | 175 | `isConnected ? 'Band Connected' : 'Band Disconnected'` |
| **Real-Time Monitor** | `realtime_monitor_screen.dart` | 226 | `provider.isConnected ? 'Connected' : 'Connecting...'` |

---

## 🎯 How to Navigate to Each Screen

### From Anywhere in Your App:

```dart
// Navigate to HealthVue Dashboard
Navigator.pushNamed(context, '/healthvue');

// Navigate to VitalFlow Screen
Navigator.pushNamed(context, '/vital-flow');

// Navigate to Real-Time Monitor
Navigator.pushNamed(context, '/realtime-monitor');
```

### Add Quick Access Button:

```dart
// Add this anywhere in your UI
FloatingActionButton(
  onPressed: () {
    Navigator.pushNamed(context, '/realtime-monitor');
  },
  child: Icon(Icons.monitor_heart),
)
```

---

## 🔧 Start Monitoring from Any Screen

Add this to your screen's `initState()`:

```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
    
    // Set your ESP8266 IP address
    sensorProvider.setDeviceIP('192.168.1.100'); // ← Change this
    
    // Start fetching data every 2 seconds
    sensorProvider.startMonitoring();
  });
}

@override
void dispose() {
  // Stop monitoring when leaving screen
  Provider.of<SensorProvider>(context, listen: false).stopMonitoring();
  super.dispose();
}
```

---

## 📱 Debug Print Statements

### What You'll See in Console:

```
═══════════════════════════════════════
🔄 FETCHING DATA FROM ESP8266
📍 Device IP: 192.168.1.100
🌐 URL: http://192.168.1.100/bpm
📡 Response Status: 200
📦 Response Body: 72.5
✅ DATA SUCCESSFULLY FETCHED!
💓 Heart Rate (BPM): 72.5
🫁 SpO2 (%): 97.3
📊 Movement Data:
   - Accel X: 0.234
   - Accel Y: -0.156
   - Accel Z: 1.023
   - Magnitude: 1.067
   - Activity Level: Light Activity
⏰ Last Update: 2026-02-04 23:54:17.123
🔗 Connection Status: Connected to ESP8266
═══════════════════════════════════════
```

### Where Debug Prints Are:

**File**: `lib/providers/sensor_provider.dart`
**Lines**: 100-165

---

## 🚀 Complete Run Command

```powershell
# Navigate to app directory
cd "c:\Users\Harshad Chavan\Desktop\Silent Sentinel\mobile\silent_sentinel_app"

# Get dependencies
flutter pub get

# Run with verbose output (to see debug prints)
flutter run -v

# OR run on specific device
flutter devices
flutter run -d <device_id>
```

---

## 📊 Data Update Frequency

- **Fetch Interval**: Every 2 seconds
- **Location**: `sensor_provider.dart` line 84
- **Change it**: Modify `Duration(seconds: 2)` to your preferred interval

---

## ✅ Verification Checklist

- [ ] ESP8266 uploaded and showing IP in Serial Monitor
- [ ] Finger placed on MAX30102 sensor
- [ ] Flutter app running: `flutter run`
- [ ] SensorProvider monitoring started
- [ ] Debug console showing data fetch messages
- [ ] UI displaying heart rate and SpO2 values
- [ ] Values updating every 2 seconds

---

## 🎨 UI Components That Auto-Update

When `provider.notifyListeners()` is called, these widgets automatically rebuild:

1. **HealthVue Dashboard**
   - Health Score Ring
   - Heart Rate Pill
   - SpO2 Pill
   - Connection Status Badge

2. **VitalFlow Screen**
   - Heart Rate Graph
   - SpO2 Trend Chart
   - Real-time line charts

3. **Real-Time Monitor**
   - Animated Heart Beat
   - SpO2 Progress Ring
   - Activity Bars
   - Live Data Feed

All wrapped in `Consumer<SensorProvider>` widgets!

---

**Quick Start**: Upload firmware → Note IP → Run `flutter run` → Navigate to screen → See data! 🎉
