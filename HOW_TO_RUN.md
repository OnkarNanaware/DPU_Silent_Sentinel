# 🚀 COMPLETE SETUP & RUN GUIDE

## 📊 WHERE YOUR DATA IS DISPLAYED

Your ESP8266 hardware data (BPM, SpO2, Movement) is displayed in **3 SCREENS**:

### 1. **HealthVue Dashboard** (`/healthvue` route)
**Location**: `lib/screens/healthvue_dashboard.dart`

**Displays:**
- ✅ **Heart Rate**: Line 251 - `'${provider.heartRate} BPM'`
- ✅ **SpO2**: Line 257 - `'${provider.oxygenSaturation}%'`
- ✅ **Connection Status**: Line 175 - Shows "Band Connected" when ESP8266 is connected
- ✅ **Health Score**: Calculated from heart rate and SpO2 (lines 37-68)

**How to Navigate:**
```dart
Navigator.pushNamed(context, '/healthvue');
```

---

### 2. **VitalFlow Screen** (`/vital-flow` route)
**Location**: `lib/screens/vital_flow_screen.dart`

**Displays:**
- ✅ **Heart Rate Graph**: Line 179 - `'${provider.heartRate} BPM'`
- ✅ **SpO2 Graph**: Line 252 - `'${provider.oxygenSaturation}%'`
- ✅ **Real-time Charts**: Uses `provider.heartRateHistory` and `provider.spo2History`
- ✅ **Trend Analysis**: Shows min, max, avg values

**How to Navigate:**
```dart
Navigator.pushNamed(context, '/vital-flow');
```

---

### 3. **Real-Time Monitor Screen** (`/realtime-monitor` route) **[NEW]**
**Location**: `lib/screens/realtime_monitor_screen.dart`

**Displays:**
- ✅ **Heart Rate**: Animated BPM with live chart
- ✅ **SpO2**: Circular progress ring
- ✅ **Movement/Activity**: Activity bars showing movement level
- ✅ **Live Data Feed**: All sensor readings in real-time
- ✅ **Device Configuration**: IP address setup panel

**How to Navigate:**
```dart
Navigator.pushNamed(context, '/realtime-monitor');
```

---

## 🔧 STEP-BY-STEP SETUP

### STEP 1: Upload ESP8266 Firmware

1. **Open Arduino IDE**

2. **Open the firmware file:**
   ```
   c:\Users\Harshad Chavan\Desktop\Silent Sentinel\hardware\esp8266_simple\esp8266_simple.ino
   ```

3. **Update WiFi credentials** (lines 11-12):
   ```cpp
   const char* ssid = "YOUR_WIFI_NAME";      // ← Change this
   const char* password = "YOUR_PASSWORD";    // ← Change this
   ```

4. **Install Required Libraries:**
   - Go to: **Tools → Manage Libraries**
   - Install:
     - `MAX30105` by SparkFun
     - `ESP8266WiFi` (built-in)
     - `ESP8266WebServer` (built-in)

5. **Select Board:**
   - **Tools → Board → ESP8266 Boards → NodeMCU 1.0 (ESP-12E Module)**

6. **Select Port:**
   - **Tools → Port → COM[X]** (your ESP8266 port)

7. **Upload:**
   - Click **Upload** button (→)
   - Wait for "Done uploading"

8. **Open Serial Monitor:**
   - **Tools → Serial Monitor**
   - Set baud rate to **115200**
   - You should see:
     ```
     Scanning I2C...
     Found device: 0x57
     MAX30102 initialized
     Connected!
     192.168.1.XXX  ← NOTE THIS IP ADDRESS!
     HTTP server started
     ```

---

### STEP 2: Run Flutter App

1. **Open Terminal/PowerShell** in the app directory:
   ```powershell
   cd "c:\Users\Harshad Chavan\Desktop\Silent Sentinel\mobile\silent_sentinel_app"
   ```

2. **Get Dependencies:**
   ```powershell
   flutter pub get
   ```

3. **Check Connected Devices:**
   ```powershell
   flutter devices
   ```
   You should see your phone/emulator listed.

4. **Run the App:**
   ```powershell
   # Run on default device
   flutter run

   # OR run on specific device
   flutter run -d <device_id>

   # For verbose output (to see debug prints)
   flutter run -v
   ```

---

### STEP 3: Connect to ESP8266

#### Option A: Using Real-Time Monitor Screen

1. **Navigate to Real-Time Monitor:**
   - From your app, navigate to: `/realtime-monitor`
   - Or add a button anywhere:
     ```dart
     ElevatedButton(
       onPressed: () => Navigator.pushNamed(context, '/realtime-monitor'),
       child: Text('Monitor'),
     )
     ```

2. **Configure Device:**
   - Tap the **Settings icon** (⚙️) in top right
   - Enter ESP8266 IP address (from Serial Monitor)
   - Tap **"Connect to Device"**

3. **Watch Data Flow!**
   - Heart rate will update every 2 seconds
   - SpO2 will be calculated
   - Movement bars will animate

#### Option B: Start Monitoring from Any Screen

Add this code to any screen's `initState()`:

```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
    sensorProvider.setDeviceIP('192.168.1.XXX'); // Your ESP8266 IP
    sensorProvider.startMonitoring();
  });
}
```

---

## 📱 DEBUG CONSOLE OUTPUT

When the app fetches data, you'll see this in your Flutter console:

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

---

## 🧪 TESTING WITHOUT HARDWARE

If you don't have the ESP8266 connected yet, you can test with ThingSpeak:

```dart
// In any screen
final sensorProvider = Provider.of<SensorProvider>(context, listen: false);
sensorProvider.toggleConnectionMode(); // Switch to ThingSpeak
sensorProvider.startMonitoring();
```

---

## 📍 DATA FLOW SUMMARY

```
┌─────────────────────┐
│   MAX30102 Sensor   │
│   (on your finger)  │
└──────────┬──────────┘
           │ I2C
           ▼
┌─────────────────────┐
│   ESP8266 NodeMCU   │
│   IP: 192.168.1.XXX │
│   Endpoint: /bpm    │
└──────────┬──────────┘
           │ HTTP GET (every 2 seconds)
           ▼
┌─────────────────────┐
│  SensorProvider     │
│  (Dart/Flutter)     │
│  - Fetches BPM      │
│  - Calculates SpO2  │
│  - Simulates Move   │
└──────────┬──────────┘
           │ notifyListeners()
           ▼
┌─────────────────────────────────────────┐
│  UI SCREENS (Auto-Update)               │
├─────────────────────────────────────────┤
│  1. HealthVue Dashboard                 │
│     - Heart Rate: ${provider.heartRate} │
│     - SpO2: ${provider.oxygenSaturation}│
│                                         │
│  2. VitalFlow Screen                    │
│     - Heart Rate Graph                  │
│     - SpO2 Trend                        │
│                                         │
│  3. Real-Time Monitor                   │
│     - Animated BPM                      │
│     - SpO2 Ring                         │
│     - Activity Bars                     │
└─────────────────────────────────────────┘
```

---

## 🎯 QUICK START CHECKLIST

- [ ] Upload ESP8266 firmware
- [ ] Note IP address from Serial Monitor
- [ ] Place finger on MAX30102 sensor
- [ ] Run Flutter app: `flutter run`
- [ ] Navigate to any of the 3 screens
- [ ] Enter IP address in settings
- [ ] Watch debug console for data
- [ ] See data displayed in UI

---

## 🔍 TROUBLESHOOTING

### No Data Showing in UI

1. **Check Debug Console** - Look for the print statements
2. **Verify Connection** - Should see "Connected to ESP8266"
3. **Check Provider** - Make sure `startMonitoring()` is called
4. **Verify IP** - Ping the ESP8266: `ping 192.168.1.XXX`

### Debug Console Shows Connection Failed

1. **Same WiFi Network** - Phone and ESP8266 must be on same network
2. **Firewall** - Check router AP Isolation settings
3. **IP Address** - Verify correct IP from Serial Monitor

### Data is 0 or --

1. **Finger Placement** - Place finger on MAX30102 sensor
2. **Wait Time** - Wait 5-10 seconds for sensor to stabilize
3. **Serial Monitor** - Check if ESP8266 is reading BPM

---

## 📞 NEED HELP?

Check these files for reference:
- Provider: `lib/providers/sensor_provider.dart`
- Screen 1: `lib/screens/healthvue_dashboard.dart`
- Screen 2: `lib/screens/vital_flow_screen.dart`
- Screen 3: `lib/screens/realtime_monitor_screen.dart`
- Firmware: `hardware/esp8266_simple/esp8266_simple.ino`

---

**You're all set! 🎉**
