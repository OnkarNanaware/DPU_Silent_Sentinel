# 🛡️ Silent Sentinel
## AI-Powered IoT Ecosystem for Healthcare & Emergency Safety

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Platform](https://img.shields.io/badge/platform-ESP8266%20%7C%20Android%20%7C%20iOS-orange)

## 📋 Table of Contents
- [Overview](#overview)
- [System Architecture](#system-architecture)
- [Features](#features)
- [Hardware Setup](#hardware-setup)
- [Software Setup](#software-setup)
- [Deployment](#deployment)
- [Usage](#usage)
- [Future Roadmap](#future-roadmap)

## 🌟 Overview

Silent Sentinel is a multi-modal safety system designed to detect life-threatening falls and personal safety threats in real-time. By combining wearable sensors with a Cloud-based Machine Learning backend, it provides automated emergency responses including hospital identification and multi-channel alerts.

### Key Capabilities
- **Fall Detection**: 6-axis motion analysis with 95%+ accuracy
- **Vital Monitoring**: Real-time heart rate and SpO2 tracking
- **Women's Safety (Aegis Mode)**: Panic button and threat pattern detection
- **Smart Alerts**: Automated emergency response with hospital locator
- **Cross-Platform**: Flutter mobile app for iOS & Android

## 🏛️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    EDGE LAYER (Hardware)                     │
│  NodeMCU ESP8266 + MPU6050 + MAX30102 + I2C LCD            │
└────────────────────┬────────────────────────────────────────┘
                     │ WiFi (HTTP POST)
┌────────────────────▼────────────────────────────────────────┐
│              INGESTION LAYER (ThingSpeak)                    │
│  Channel A: Motion Data | Channel B: GPS Data              │
└────────────────────┬────────────────────────────────────────┘
                     │ REST API
┌────────────────────▼────────────────────────────────────────┐
│           INTELLIGENCE LAYER (Flask + ML)                    │
│  Feature Extraction → Random Forest → Alert Logic          │
└────────────────────┬────────────────────────────────────────┘
                     │ SMTP + Overpass API
┌────────────────────▼────────────────────────────────────────┐
│            PRESENTATION LAYER (Flutter App)                  │
│  Dashboard | Aegis Mode | Contact Management               │
└─────────────────────────────────────────────────────────────┘
```

## ✨ Features

### 🔴 Fall Detection System
- Real-time 6-axis motion analysis (accelerometer + gyroscope)
- 48 statistical features extracted per window
- Random Forest classifier trained on 370K+ data points
- Automatic hospital locator within 2km radius

### 💓 Health Monitoring
- Continuous heart rate tracking via MAX30102
- SpO2 (blood oxygen) monitoring
- Post-fall vitality confirmation
- High-stress threshold detection

### 🚨 Women's Safety (Aegis Mode)
- Physical panic button trigger
- Gesture-based silent alert (high-intensity jerk)
- Discrete emergency notifications
- GPS coordinate sharing with trusted contacts

### 📱 Mobile Application
- Real-time vital signs dashboard
- Live location tracking
- Emergency contact management
- Historical data visualization

## 🔧 Hardware Setup

### Components Required
| Component | Model | Quantity | Purpose |
|-----------|-------|----------|---------|
| Microcontroller | NodeMCU ESP8266 | 1 | Main controller |
| Motion Sensor | MPU6050 | 1 | Fall detection |
| Health Sensor | MAX30102 | 1 | Heart rate & SpO2 |
| Display | I2C LCD 16x2 | 1 | Status display |
| Power | 3.7V Li-ion Battery | 1 | Portable power |
| Misc | Jumper wires, breadboard | - | Connections |

### Pin Configuration
```
NodeMCU ESP8266:
├── D1 (GPIO5)  → SCL (I2C Clock)
├── D2 (GPIO4)  → SDA (I2C Data)
├── D3 (GPIO0)  → Panic Button (with pull-up)
├── 3V3         → VCC (All sensors)
└── GND         → GND (All sensors)

I2C Addresses:
├── MPU6050:  0x68
├── MAX30102: 0x57
└── LCD:      0x27
```

### Wiring Diagram
See `hardware/docs/wiring_diagram.png` for detailed connections.

## 💻 Software Setup

### Prerequisites
- **Arduino IDE** 1.8.19+ with ESP8266 board support
- **Python** 3.9+ with pip
- **Flutter** 3.10+ with Dart SDK
- **Node.js** 16+ (for Firebase CLI)

### 1. Hardware Firmware

```bash
cd hardware/firmware
# Install required libraries via Arduino IDE Library Manager:
# - ESP8266WiFi
# - Wire
# - LiquidCrystal_I2C
# - Adafruit_MPU6050
# - MAX30105

# Configure WiFi credentials in config.h
# Upload to NodeMCU via Arduino IDE
```

### 2. Backend Service

```bash
cd backend
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt

# Configure environment variables
cp .env.example .env
# Edit .env with your credentials

# Train the ML model (optional - pre-trained model included)
python ml/train_model.py

# Run locally
python app.py
```

### 3. Mobile App

```bash
cd mobile/silent_sentinel_app
flutter pub get

# Configure Firebase
# 1. Create project at console.firebase.google.com
# 2. Download google-services.json (Android) and GoogleService-Info.plist (iOS)
# 3. Place in respective directories

# Run on device
flutter run
```

## 🚀 Deployment

### Backend (Render)
1. Create account at [render.com](https://render.com)
2. Connect GitHub repository
3. Create new Web Service
4. Configure environment variables
5. Deploy from `backend` directory

### Mobile App
- **Android**: `flutter build apk --release`
- **iOS**: `flutter build ios --release` (requires Mac + Xcode)

## 📖 Usage

### Initial Setup
1. Power on the wearable device
2. Connect to WiFi (auto-connects to configured network)
3. Open Flutter app and create account
4. Add emergency contacts
5. Pair device via ThingSpeak channel ID

### Normal Operation
- LCD displays: "System Stable" + Heart Rate
- Data transmitted every 1 second to cloud
- App shows real-time vitals

### Emergency Scenarios

**Fall Detected:**
1. Device detects fall pattern
2. LCD shows "FALL DETECTED!"
3. Backend confirms with ML model
4. Email sent to emergency contacts with:
   - Google Maps location link
   - Nearby hospitals list
   - User medical ID

**Aegis Mode Activated:**
1. User presses panic button OR performs jerk gesture
2. Silent alert sent (LCD remains normal)
3. GPS coordinates shared with trusted contacts
4. App prompts for safety check-in

## 🛣️ Future Roadmap

### Hardware Enhancements
- [ ] Upgrade to ESP32 for dual-core processing
- [ ] Add Bluetooth Low Energy (BLE) support
- [ ] Integrate GPS module (NEO-6M)
- [ ] Implement deep-sleep power optimization
- [ ] Design custom PCB for wearable form factor

### AI/ML Improvements
- [ ] LSTM networks for walking pattern anomaly detection
- [ ] Pre-fall prediction (5-10 seconds advance warning)
- [ ] Acoustic sensing for distress detection
- [ ] Multi-user activity recognition

### Software Features
- [ ] WebRTC video call integration
- [ ] Caregiver dashboard (web portal)
- [ ] Historical analytics and insights
- [ ] Multi-language support
- [ ] Offline mode with local storage

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## 📧 Contact

**Project Maintainer**: Harshad Chavan  
**Email**: [Your Email]  
**GitHub**: [Your GitHub Profile]

---

**⚠️ Disclaimer**: This is a prototype system for educational and research purposes. It should not be used as the sole safety mechanism in critical situations. Always maintain traditional emergency response systems.
