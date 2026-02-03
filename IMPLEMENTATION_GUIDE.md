# 🎓 Silent Sentinel - Complete Implementation Guide

## 📚 Table of Contents
1. [Hardware Assembly](#hardware-assembly)
2. [Firmware Upload](#firmware-upload)
3. [Backend Deployment](#backend-deployment)
4. [Mobile App Setup](#mobile-app-setup)
5. [Testing & Validation](#testing--validation)
6. [Troubleshooting](#troubleshooting)

---

## 🔧 Hardware Assembly

### What You'll Need
- **NodeMCU ESP8266** - Main microcontroller
- **MPU6050** - Motion sensor (accelerometer + gyroscope)
- **MAX30102** - Heart rate & SpO2 sensor
- **I2C LCD 16x2** - Display with I2C backpack
- **Push Button** - For panic alerts
- **Breadboard** - For prototyping
- **Jumper Wires** - Male-to-male connections
- **Micro USB Cable** - For power and programming

### Wiring Instructions

**All I2C devices share the same bus:**

```
NodeMCU ESP8266 Connections:
┌─────────────────────────────────┐
│ D1 (GPIO5)  → SCL (All I2C)    │
│ D2 (GPIO4)  → SDA (All I2C)    │
│ D3 (GPIO0)  → Panic Button     │
│ 3V3         → VCC (All sensors)│
│ GND         → GND (All sensors)│
└─────────────────────────────────┘
```

**Step-by-Step:**

1. **Power Rails**
   - Connect NodeMCU 3V3 to breadboard + rail
   - Connect NodeMCU GND to breadboard - rail

2. **I2C Bus**
   - Create SCL line from D1
   - Create SDA line from D2

3. **MPU6050**
   - VCC → + rail
   - GND → - rail
   - SCL → D1 line
   - SDA → D2 line
   - AD0 → GND (sets address to 0x68)

4. **MAX30102**
   - VIN → + rail
   - GND → - rail
   - SCL → D1 line (shared)
   - SDA → D2 line (shared)

5. **I2C LCD**
   - VCC → + rail (or VIN for 5V)
   - GND → - rail
   - SCL → D1 line (shared)
   - SDA → D2 line (shared)

6. **Panic Button**
   - One pin → D3
   - Other pin → GND

### Verification
Run I2C scanner to verify addresses:
- `0x27` - LCD
- `0x57` - MAX30102
- `0x68` - MPU6050

---

## 💻 Firmware Upload

### 1. Install Arduino IDE
Download from [arduino.cc](https://www.arduino.cc/en/software)

### 2. Add ESP8266 Board Support
1. File → Preferences
2. Additional Board Manager URLs:
   ```
   http://arduino.esp8266.com/stable/package_esp8266com_index.json
   ```
3. Tools → Board → Boards Manager
4. Search "esp8266" → Install

### 3. Install Libraries
Sketch → Include Library → Manage Libraries

Install these:
- **ESP8266WiFi** (built-in)
- **Wire** (built-in)
- **LiquidCrystal_I2C** by Frank de Brabander
- **Adafruit MPU6050**
- **Adafruit Unified Sensor**
- **SparkFun MAX3010x**

### 4. Configure WiFi & ThingSpeak

Edit `hardware/firmware/config.h`:

```cpp
#define WIFI_SSID "Your_WiFi_Name"
#define WIFI_PASSWORD "Your_WiFi_Password"
#define THINGSPEAK_CHANNEL_ID 1234567
#define THINGSPEAK_API_KEY "YOUR_WRITE_API_KEY"
```

### 5. Upload Firmware

1. Connect NodeMCU via USB
2. Tools → Board → "NodeMCU 1.0 (ESP-12E Module)"
3. Tools → Port → Select COM port
4. Tools → Upload Speed → "115200"
5. Open `silent_sentinel.ino`
6. Click Upload (→)

### 6. Verify
Open Serial Monitor (115200 baud):
```
=== Silent Sentinel Starting ===
WiFi Connected!
MPU6050 initialized
MAX30102 initialized
LCD initialized
=== Initialization Complete ===
```

---

## 🌐 Backend Deployment

### Local Development

1. **Install Python 3.9+**
   Download from [python.org](https://www.python.org)

2. **Setup Virtual Environment**
   ```bash
   cd backend
   python -m venv venv
   
   # Windows
   venv\Scripts\activate
   
   # Mac/Linux
   source venv/bin/activate
   ```

3. **Install Dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure Environment**
   ```bash
   copy .env.example .env
   ```
   
   Edit `.env`:
   ```env
   THINGSPEAK_CHANNEL_ID=your_channel_id
   THINGSPEAK_READ_API_KEY=your_read_key
   SMTP_EMAIL=your_email@gmail.com
   SMTP_PASSWORD=your_app_password
   EMERGENCY_EMAIL_1=contact1@example.com
   EMERGENCY_EMAIL_2=contact2@example.com
   ```

5. **Train ML Model**
   ```bash
   cd ml
   python train_model.py
   cd ..
   ```

6. **Run Server**
   ```bash
   python app.py
   ```
   
   Server runs at `http://localhost:5000`

### Production Deployment (Render)

1. **Create Render Account**
   Go to [render.com](https://render.com)

2. **Create Web Service**
   - Connect GitHub repository
   - Root directory: `backend`
   - Build command: `pip install -r requirements.txt`
   - Start command: `python app.py`

3. **Set Environment Variables**
   Add all variables from `.env` in Render dashboard

4. **Deploy**
   Render will auto-deploy on push

---

## 📱 Mobile App Setup

### Prerequisites
- **Flutter SDK** 3.10+ ([flutter.dev](https://flutter.dev))
- **Android Studio** or **Xcode** (for iOS)
- **Firebase Account** ([console.firebase.google.com](https://console.firebase.google.com))

### 1. Install Flutter

```bash
# Verify installation
flutter doctor
```

### 2. Setup Firebase

1. **Create Firebase Project**
   - Go to Firebase Console
   - Create new project
   - Enable Authentication & Firestore

2. **Add Android App**
   - Package name: `com.silentsentinel.app`
   - Download `google-services.json`
   - Place in `mobile/silent_sentinel_app/android/app/`

3. **Add iOS App** (if building for iOS)
   - Bundle ID: `com.silentsentinel.app`
   - Download `GoogleService-Info.plist`
   - Place in `mobile/silent_sentinel_app/ios/Runner/`

### 3. Install Dependencies

```bash
cd mobile/silent_sentinel_app
flutter pub get
```

### 4. Configure API Endpoints

Edit `lib/providers/sensor_provider.dart`:

```dart
final String _thingSpeakChannelId = 'YOUR_CHANNEL_ID';
final String _thingSpeakReadApiKey = 'YOUR_READ_API_KEY';
final String _backendUrl = 'https://your-backend.onrender.com';
```

### 5. Run App

```bash
# Connect device or start emulator
flutter devices

# Run app
flutter run
```

### 6. Build Release

**Android:**
```bash
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

**iOS:**
```bash
flutter build ios --release
# Requires Mac + Xcode
```

---

## 🧪 Testing & Validation

### Hardware Tests

**Test 1: Sensor Detection**
```
Expected: Serial Monitor shows all sensors initialized
Action: Check Serial Monitor output
```

**Test 2: Motion Detection**
```
Expected: Acceleration values change when moved
Action: Move/shake the device, watch Serial Monitor
```

**Test 3: Heart Rate**
```
Expected: Heart rate appears on LCD after 10 seconds
Action: Place finger on MAX30102, wait
```

**Test 4: WiFi Connection**
```
Expected: "WiFi Connected!" in Serial Monitor
Action: Power on device, wait 20 seconds
```

**Test 5: ThingSpeak Upload**
```
Expected: Data appears in ThingSpeak charts
Action: Check ThingSpeak channel after 1 minute
```

### Backend Tests

**Test 1: Health Check**
```bash
curl http://localhost:5000/api/health
```
Expected: `{"status": "healthy", ...}`

**Test 2: Monitor Endpoint**
```bash
curl http://localhost:5000/api/monitor
```
Expected: Sensor data with prediction

**Test 3: Hospital Finder**
```bash
curl "http://localhost:5000/api/hospitals?lat=19.0760&lon=72.8777"
```
Expected: List of nearby hospitals

### Mobile App Tests

**Test 1: Login**
```
Action: Enter any email/password
Expected: Navigate to home screen
```

**Test 2: Dashboard**
```
Expected: See real-time heart rate and motion data
Action: Wait for data to load
```

**Test 3: Aegis Button**
```
Action: Long-press the red button for 3 seconds
Expected: Alert dialog appears
```

### End-to-End Tests

**Test 1: Fall Detection**
```
1. Shake NodeMCU vigorously
2. Check LCD: Should show "FALL DETECTED!"
3. Check email: Should receive alert within 10 seconds
4. Email should contain: Location, vitals, nearby hospitals
```

**Test 2: Panic Button**
```
1. Press panic button on hardware
2. Check Serial Monitor: "AEGIS MODE ACTIVATED"
3. Check email: Should receive panic alert
4. LCD should remain normal (discrete mode)
```

**Test 3: Mobile Integration**
```
1. Open mobile app
2. Dashboard should show live heart rate
3. Fall detection card should update
4. Press Aegis button in app
5. Should receive emergency alert
```

---

## 🔧 Troubleshooting

### Hardware Issues

**LCD Not Displaying**
- Check I2C address with scanner
- Adjust contrast potentiometer
- Try 5V instead of 3.3V
- Verify wiring

**MPU6050 Not Found**
- Check SCL/SDA connections
- Ensure AD0 connected to GND
- Try different I2C speed: `Wire.setClock(100000);`

**MAX30102 No Reading**
- Cover sensor completely with finger
- Don't press too hard
- Wait 10-15 seconds
- Adjust LED brightness in config.h

**WiFi Won't Connect**
- Verify SSID and password
- Ensure 2.4GHz network (not 5GHz)
- Move closer to router
- Check for special characters in password

### Backend Issues

**Module Not Found**
```bash
# Ensure virtual environment is activated
venv\Scripts\activate
pip install -r requirements.txt
```

**ThingSpeak Connection Failed**
- Verify API keys are correct
- Check channel ID
- Ensure channel is public or API key has access

**Email Not Sending**
- Use Gmail App Password (not regular password)
- Enable 2FA on Gmail account
- Verify SMTP settings: smtp.gmail.com:587
- Check spam folder

### Mobile App Issues

**Build Failed**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

**Firebase Error**
- Verify google-services.json is in correct location
- Check package name matches Firebase config
- Ensure Firebase is initialized in main.dart

**No Data Showing**
- Verify ThingSpeak API keys in sensor_provider.dart
- Check backend URL is correct
- Ensure device has internet connection

---

## 📊 Success Checklist

- [ ] Hardware assembled and wired correctly
- [ ] All I2C devices detected (0x27, 0x57, 0x68)
- [ ] Firmware uploaded successfully
- [ ] WiFi connected
- [ ] Data appearing on ThingSpeak
- [ ] Backend running and responding
- [ ] ML model trained and loaded
- [ ] Mobile app builds and runs
- [ ] Firebase configured
- [ ] Fall detection triggers email
- [ ] Panic button sends alert
- [ ] Mobile app shows real-time data

---

## 🎯 Next Steps After Setup

1. **Calibration**
   - Collect real fall data
   - Retrain ML model with actual data
   - Adjust thresholds for your use case

2. **Optimization**
   - Implement battery optimization
   - Add offline data storage
   - Improve ML accuracy

3. **Deployment**
   - Design wearable enclosure
   - Create custom PCB
   - Add GPS module

4. **Scaling**
   - Multi-user support
   - Caregiver dashboard
   - Analytics platform

---

## 📞 Support Resources

- **Hardware Guide**: `hardware/docs/HARDWARE_SETUP.md`
- **Quick Start**: `QUICKSTART.md`
- **Project Summary**: `PROJECT_SUMMARY.md`
- **README**: `README.md`

---

**You're all set! Start with hardware assembly and work your way through each section. Good luck! 🚀**
