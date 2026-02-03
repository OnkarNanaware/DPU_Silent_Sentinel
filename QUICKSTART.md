# 🚀 Silent Sentinel - Quick Start Guide

## 📁 Project Structure

```
Silent Sentinel/
│
├── hardware/                          # Hardware & Firmware
│   ├── firmware/
│   │   ├── silent_sentinel.ino       # Main Arduino sketch
│   │   └── config.h                  # Hardware configuration
│   └── docs/
│       ├── HARDWARE_SETUP.md         # Detailed hardware guide
│       └── wiring_diagram.png        # Visual wiring reference
│
├── backend/                           # Flask Backend API
│   ├── app.py                        # Main Flask application
│   ├── requirements.txt              # Python dependencies
│   ├── .env.example                  # Environment variables template
│   ├── services/
│   │   ├── thingspeak_service.py    # ThingSpeak API integration
│   │   ├── ml_service.py            # ML inference engine
│   │   ├── alert_service.py         # Email alert system
│   │   └── hospital_service.py      # Hospital locator
│   └── ml/
│       ├── train_model.py           # Model training script
│       ├── models/                  # Trained models (generated)
│       └── data/                    # Training data
│
├── mobile/                           # Flutter Mobile App
│   └── silent_sentinel_app/
│       ├── lib/
│       │   ├── main.dart           # App entry point
│       │   ├── screens/            # UI screens
│       │   ├── providers/          # State management
│       │   ├── services/           # API services
│       │   ├── models/             # Data models
│       │   ├── widgets/            # Reusable components
│       │   └── utils/              # Utilities & theme
│       ├── pubspec.yaml            # Flutter dependencies
│       └── android/ios/            # Platform-specific code
│
├── docs/                            # Documentation
│   ├── API.md                      # API documentation
│   ├── DEPLOYMENT.md               # Deployment guide
│   └── ARCHITECTURE.md             # System architecture
│
├── .gitignore                      # Git ignore rules
└── README.md                       # Project overview
```

## 🎯 Getting Started (3 Steps)

### Step 1: Hardware Setup (30 minutes)

1. **Gather Components**
   - NodeMCU ESP8266
   - MPU6050, MAX30102, I2C LCD
   - Breadboard, jumper wires, push button

2. **Wire Everything**
   - Follow `hardware/docs/HARDWARE_SETUP.md`
   - All I2C devices share D1 (SCL) and D2 (SDA)
   - Button connects to D3

3. **Upload Firmware**
   ```bash
   # Install Arduino IDE and ESP8266 board support
   # Install required libraries (see HARDWARE_SETUP.md)
   
   # Edit config.h with your WiFi credentials
   # Open silent_sentinel.ino in Arduino IDE
   # Select Board: NodeMCU 1.0 (ESP-12E Module)
   # Upload!
   ```

4. **Verify**
   - LCD shows "System Ready"
   - Serial Monitor shows sensor data
   - Data appears on ThingSpeak

### Step 2: Backend Setup (15 minutes)

1. **Install Python Dependencies**
   ```bash
   cd backend
   python -m venv venv
   
   # Windows
   venv\Scripts\activate
   
   # Mac/Linux
   source venv/bin/activate
   
   pip install -r requirements.txt
   ```

2. **Configure Environment**
   ```bash
   # Copy template
   copy .env.example .env
   
   # Edit .env with your credentials:
   # - ThingSpeak API keys
   # - Gmail SMTP credentials
   # - Emergency contact emails
   ```

3. **Train ML Model (Optional)**
   ```bash
   cd ml
   python train_model.py
   # This generates fall_detection_model.pkl
   ```

4. **Run Backend**
   ```bash
   python app.py
   # Server starts on http://localhost:5000
   ```

5. **Test API**
   ```bash
   # Open browser to http://localhost:5000
   # Should see: {"status": "online", ...}
   ```

### Step 3: Mobile App Setup (20 minutes)

1. **Install Flutter**
   - Download from [flutter.dev](https://flutter.dev)
   - Add to PATH
   - Run `flutter doctor`

2. **Setup Firebase**
   - Create project at [console.firebase.google.com](https://console.firebase.google.com)
   - Add Android/iOS apps
   - Download `google-services.json` (Android)
   - Download `GoogleService-Info.plist` (iOS)
   - Place in respective directories

3. **Install Dependencies**
   ```bash
   cd mobile/silent_sentinel_app
   flutter pub get
   ```

4. **Run App**
   ```bash
   # Connect device or start emulator
   flutter run
   ```

## 🔧 Configuration Checklist

### ThingSpeak Setup
- [ ] Create account at [thingspeak.com](https://thingspeak.com)
- [ ] Create new channel with 8 fields:
  - Field 1: Accel X
  - Field 2: Accel Y
  - Field 3: Accel Z
  - Field 4: Gyro X
  - Field 5: Gyro Y
  - Field 6: Gyro Z
  - Field 7: Heart Rate
  - Field 8: Alert Status (0=normal, 1=fall, 2=panic)
- [ ] Copy Channel ID and Write API Key
- [ ] Update `hardware/firmware/config.h`
- [ ] Update `backend/.env`

### Gmail SMTP Setup
- [ ] Enable 2-Factor Authentication on Gmail
- [ ] Generate App Password:
  - Go to Google Account → Security
  - 2-Step Verification → App passwords
  - Select "Mail" and "Other (Custom name)"
  - Copy 16-character password
- [ ] Update `backend/.env` with email and app password

### WiFi Configuration
- [ ] Ensure 2.4GHz WiFi (ESP8266 doesn't support 5GHz)
- [ ] Update SSID and password in `config.h`
- [ ] Test connection strength near deployment location

## 🧪 Testing the Complete System

### Test 1: Hardware → Cloud
1. Power on NodeMCU
2. Wait for "System Ready" on LCD
3. Check ThingSpeak channel - data should appear every second
4. Move the device - acceleration values should change

### Test 2: Fall Detection
1. Shake the device vigorously (simulate fall)
2. LCD should show "FALL DETECTED!"
3. Check backend logs - should show fall prediction
4. Emergency email should be sent

### Test 3: Panic Button
1. Press the panic button
2. LCD remains normal (discrete mode)
3. Backend receives panic signal
4. Emergency email sent with "PANIC BUTTON ACTIVATED"

### Test 4: Mobile App
1. Open app and login
2. Dashboard shows real-time heart rate
3. Location updates in background
4. Can view historical data

## 📊 Monitoring & Debugging

### Hardware Debugging
```bash
# Open Serial Monitor (115200 baud)
# You should see:
[0] === Silent Sentinel Starting ===
[500] I2C initialized
[1000] WiFi Connected!
[1500] MPU6050 initialized
[2000] MAX30102 initialized
[2500] === Initialization Complete ===
[3000] Accel: 0.05, -0.02, 1.01 | Mag: 1.01
[4000] HR: 75 BPM | SpO2: 98%
```

### Backend Debugging
```bash
# Check logs
tail -f logs/app.log

# Test endpoints
curl http://localhost:5000/api/health
curl http://localhost:5000/api/monitor
```

### Mobile App Debugging
```bash
# Run with verbose logging
flutter run -v

# Check device logs
flutter logs
```

## 🚨 Common Issues & Solutions

### Issue: WiFi Won't Connect
**Solution:**
- Verify SSID and password are correct
- Ensure 2.4GHz network (not 5GHz)
- Move closer to router
- Check for special characters in password

### Issue: I2C Device Not Found
**Solution:**
- Run I2C scanner to verify addresses
- Check wiring - ensure SCL/SDA not swapped
- Verify power connections (3.3V, GND)
- Try different I2C speed: `Wire.setClock(100000);`

### Issue: Heart Rate Always 0
**Solution:**
- Place finger gently on sensor (don't press hard)
- Wait 10-15 seconds for stabilization
- Ensure good contact with skin
- Adjust LED brightness in config.h

### Issue: Backend Can't Fetch ThingSpeak Data
**Solution:**
- Verify Read API Key is correct
- Check Channel ID matches
- Ensure channel is public or API key has access
- Test ThingSpeak API directly in browser

### Issue: No Emergency Emails
**Solution:**
- Verify Gmail App Password (not regular password)
- Check SMTP settings (smtp.gmail.com:587)
- Ensure 2FA is enabled on Gmail
- Check spam folder
- Verify emergency email addresses are correct

## 📈 Next Steps

Once everything is working:

1. **Calibration**
   - Collect real fall data
   - Retrain ML model with actual data
   - Adjust thresholds in config.h

2. **Optimization**
   - Implement deep sleep for battery saving
   - Add local storage for offline operation
   - Optimize ThingSpeak update frequency

3. **Deployment**
   - Deploy backend to Render/Heroku
   - Build production Flutter app
   - Design wearable enclosure

4. **Testing**
   - Conduct real-world fall tests
   - Test in various scenarios
   - Validate with multiple users

## 📚 Additional Resources

- **Hardware Setup**: `hardware/docs/HARDWARE_SETUP.md`
- **API Documentation**: `docs/API.md`
- **Deployment Guide**: `docs/DEPLOYMENT.md`
- **Architecture**: `docs/ARCHITECTURE.md`

## 🆘 Getting Help

If you're stuck:
1. Check Serial Monitor for error messages
2. Review logs in backend
3. Verify all API keys and credentials
4. Test each component individually
5. Check GitHub Issues for similar problems

## 🎉 Success Criteria

You'll know everything is working when:
- ✅ LCD shows real-time heart rate
- ✅ ThingSpeak charts update every second
- ✅ Backend API responds to /api/health
- ✅ Fall detection triggers email alert
- ✅ Panic button sends discrete alert
- ✅ Mobile app shows live dashboard

---

**Ready to build? Start with Step 1! 🚀**
