# Silent Sentinel - Real-Time Health Monitoring

## 📱 Flutter App with ESP8266 Integration

This guide will help you connect your Flutter mobile app to your ESP8266 hardware to display real-time heart rate (BPM), SpO2, and movement data.

---

## 🔧 Hardware Setup

### Components Required
- **NodeMCU ESP8266**
- **MAX30102** Heart Rate & SpO2 Sensor
- **MPU6050** Accelerometer/Gyroscope (optional, for real movement data)

### Wiring
```
MAX30102 → ESP8266
- VIN → 3.3V
- GND → GND
- SDA → D2 (GPIO4)
- SCL → D1 (GPIO5)
```

### Upload Firmware
1. Open `hardware/esp8266_simple/esp8266_simple.ino` in Arduino IDE
2. Update WiFi credentials:
   ```cpp
   const char* ssid = "YOUR_WIFI_NAME";
   const char* password = "YOUR_WIFI_PASSWORD";
   ```
3. Install required libraries:
   - ESP8266WiFi
   - ESP8266WebServer
   - MAX30105 (SparkFun)
   - Wire
4. Select **Board**: NodeMCU 1.0 (ESP-12E Module)
5. Upload the code
6. Open Serial Monitor (115200 baud) to see the IP address

---

## 📱 Flutter App Setup

### 1. Navigate to Mobile App Directory
```bash
cd "c:\Users\Harshad Chavan\Desktop\Silent Sentinel\mobile\silent_sentinel_app"
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run the App
```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For specific device
flutter devices
flutter run -d <device_id>
```

---

## 🌐 Connecting to ESP8266

### Method 1: Direct Connection (Recommended)

1. **Launch the app** and navigate to the Real-Time Monitor screen
2. **Tap the Settings icon** (⚙️) in the top right
3. **Enter your ESP8266 IP address** (shown in Serial Monitor)
   - Example: `192.168.1.100`
4. **Tap "Connect to Device"**
5. The app will start displaying real-time data!

### Method 2: Navigate Programmatically

Add a button to navigate to the monitor screen from any existing screen:

```dart
ElevatedButton(
  onPressed: () {
    Navigator.pushNamed(context, '/realtime-monitor');
  },
  child: const Text('Real-Time Monitor'),
)
```

---

## 📊 Available API Endpoints

Your ESP8266 exposes the following endpoints:

| Endpoint | Description | Response Format |
|----------|-------------|-----------------|
| `/bpm` | Heart rate only | Plain text: `72.5` |
| `/spo2` | Blood oxygen only | Plain text: `98.2` |
| `/movement` | Accelerometer data | JSON: `{"x":0.1,"y":0.2,"z":1.0,"magnitude":1.02}` |
| `/data` | All sensor data | JSON: `{"bpm":72.5,"spo2":98.2,"movement":{...}}` |
| `/status` | Device status | JSON: `{"connected":true,"device":"ESP8266",...}` |

### Testing Endpoints

You can test the endpoints in your browser or using curl:

```bash
# Get heart rate
curl http://192.168.1.100/bpm

# Get all data
curl http://192.168.1.100/data

# Get device status
curl http://192.168.1.100/status
```

---

## 🎨 Features

### Real-Time Monitoring Screen

The Flutter app includes a beautiful, animated monitoring screen with:

✅ **Heart Rate Display**
- Large, animated BPM value
- Real-time heart rate chart
- Status indicators (Normal, Low, High, Elevated)

✅ **SpO2 Monitor**
- Circular progress ring
- Percentage display
- Color-coded status (Normal, Low, Critical)

✅ **Activity Tracker**
- Animated activity bars
- Activity level labels (Resting, Light, Moderate, High)
- Acceleration magnitude

✅ **Live Data Feed**
- Connection status
- Last update timestamp
- All sensor readings
- Device information

✅ **Configuration Panel**
- Easy IP address setup
- Connection mode toggle (Direct/ThingSpeak)
- One-tap connect

---

## 🔄 Data Flow

```
┌─────────────────┐
│   MAX30102      │ ──► Heart Rate (BPM)
│   Sensor        │ ──► SpO2 (%)
└─────────────────┘
         │
         ▼
┌─────────────────┐
│   ESP8266       │ ──► HTTP Server
│   NodeMCU       │     (Port 80)
└─────────────────┘
         │
         ▼ WiFi
┌─────────────────┐
│  Flutter App    │ ──► Real-Time Display
│  (HTTP Client)  │     (Updates every 2s)
└─────────────────┘
```

---

## 🐛 Troubleshooting

### App Can't Connect to ESP8266

1. **Check WiFi Network**
   - Ensure both ESP8266 and phone are on the same WiFi network
   - ESP8266 doesn't support 5GHz networks (use 2.4GHz only)

2. **Verify IP Address**
   - Check Serial Monitor for the correct IP
   - Try pinging the IP from your computer: `ping 192.168.1.100`

3. **Firewall Issues**
   - Some routers block device-to-device communication
   - Try disabling AP Isolation in router settings

### No Heart Rate Data

1. **Sensor Placement**
   - Place finger firmly on MAX30102 sensor
   - Don't press too hard (restricts blood flow)
   - Wait 5-10 seconds for stabilization

2. **Check Wiring**
   - Verify I2C connections (SDA, SCL)
   - Ensure 3.3V power (not 5V!)

3. **Serial Monitor**
   - Check for "MAX30102 NOT FOUND!" error
   - Verify I2C device scan shows 0x57

### App Shows "Connection Failed"

1. **Network Issues**
   - Check if ESP8266 is connected to WiFi
   - Verify IP address hasn't changed (use static IP if needed)

2. **Timeout**
   - Increase timeout in `sensor_provider.dart` if needed
   - Check network latency

---

## 🚀 Advanced Features

### Add Real MPU6050 Movement Data

If you have an MPU6050 accelerometer, replace the simulated movement data:

```cpp
#include <Adafruit_MPU6050.h>

Adafruit_MPU6050 mpu;

void setup() {
  // ... existing code ...
  
  if (!mpu.begin()) {
    Serial.println("MPU6050 not found!");
  }
  mpu.setAccelerometerRange(MPU6050_RANGE_2_G);
}

void loop() {
  // ... existing code ...
  
  sensors_event_t a, g, temp;
  mpu.getEvent(&a, &g, &temp);
  
  accelX = a.acceleration.x / 9.81;
  accelY = a.acceleration.y / 9.81;
  accelZ = a.acceleration.z / 9.81;
  accelMagnitude = sqrt(accelX*accelX + accelY*accelY + accelZ*accelZ);
}
```

### Improve SpO2 Accuracy

The current SpO2 calculation is simplified. For better accuracy:

1. Use the SparkFun MAX3010x library's built-in SpO2 algorithm
2. Calibrate the sensor with known SpO2 values
3. Implement proper DC removal and AC signal processing

---

## 📝 Code Structure

### Flutter App
```
lib/
├── screens/
│   └── realtime_monitor_screen.dart  ← Main monitoring UI
├── providers/
│   └── sensor_provider.dart          ← Data fetching & state management
└── main.dart                          ← App entry & routing
```

### ESP8266 Firmware
```
hardware/
└── esp8266_simple/
    └── esp8266_simple.ino            ← HTTP server & sensor reading
```

---

## 🎯 Next Steps

1. **Test the connection** with your ESP8266
2. **Calibrate sensors** for accurate readings
3. **Add fall detection** using accelerometer data
4. **Implement alerts** for abnormal vitals
5. **Store historical data** for trend analysis

---

## 📞 Support

If you encounter issues:
1. Check Serial Monitor output
2. Verify network connectivity
3. Test endpoints with curl/browser
4. Review Flutter debug console

---

## 🎨 Customization

### Change Update Frequency

In `sensor_provider.dart`:
```dart
Timer.periodic(
  const Duration(seconds: 2), // Change this value
  (_) => fetchSensorData(),
);
```

### Modify UI Colors

The app uses a gradient theme. Customize in `realtime_monitor_screen.dart`:
```dart
colors: [
  const Color(0xFF667eea),  // Change these
  const Color(0xFF764ba2),
  const Color(0xFFf093fb),
],
```

---

**Happy Monitoring! 💓📊**
