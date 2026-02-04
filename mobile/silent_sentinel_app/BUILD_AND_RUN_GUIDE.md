# 🔧 **Silent Sentinel - Build & Run Guide**

## **✅ Quick Start (Recommended)**

### **Option 1: Using the PowerShell Script**
```powershell
.\run_app.ps1
```

### **Option 2: Manual Commands**
```powershell
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Run in debug mode (faster)
flutter run --debug
```

---

## **📱 System Requirements**

### **Minimum Requirements:**
- ✅ **Android Version**: 8.0 (API 26) or higher
- ✅ **Flutter**: 3.0+
- ✅ **Java**: JDK 17
- ✅ **Gradle**: 8.11.1 (auto-downloaded)

### **Check Your Setup:**
```powershell
flutter doctor -v
```

---

## **🐛 Common Issues & Solutions**

### **Issue 1: "minSdk version" Error**

**Error Message:**
```
The project's minSdk version to at least 26
```

**Solution:**
✅ **Already Fixed!** The `android/app/build.gradle.kts` has been updated to use `minSdk = 26`.

If you still see this error:
1. Delete the `android/.gradle` folder
2. Run `flutter clean`
3. Run `flutter pub get`
4. Try again

---

### **Issue 2: Gradle Build Fails**

**Error Message:**
```
Gradle task assembleDebug failed with exit code 1
```

**Solutions:**

#### **A. Clear Gradle Cache**
```powershell
# Navigate to android folder
cd android

# Clean Gradle
.\gradlew clean

# Go back
cd ..

# Clean Flutter
flutter clean
flutter pub get
```

#### **B. Delete Build Folders**
```powershell
# Delete these folders manually:
android\.gradle
android\app\build
build
.dart_tool

# Then run:
flutter pub get
flutter run
```

#### **C. Restart Gradle Daemon**
```powershell
cd android
.\gradlew --stop
cd ..
flutter run
```

---

### **Issue 3: Device Not Detected**

**Error Message:**
```
No devices found
```

**Solutions:**

1. **Enable USB Debugging:**
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go to Settings → Developer Options
   - Enable "USB Debugging"

2. **Check Connection:**
   ```powershell
   flutter devices
   ```

3. **Authorize Computer:**
   - When you connect your phone, a popup should appear
   - Tap "Allow" to authorize USB debugging

---

### **Issue 4: Slow Gradle Build**

**Why It's Slow:**
- First build downloads all dependencies (~2-5 minutes)
- Gradle daemon initialization
- Android SDK components

**Speed Up:**

1. **Use Debug Mode (Not Release):**
   ```powershell
   flutter run --debug  # Much faster!
   ```

2. **Enable Gradle Daemon:**
   Already enabled in `gradle.properties`

3. **Increase Gradle Memory:**
   Edit `android/gradle.properties`:
   ```properties
   org.gradle.jvmargs=-Xmx2048m -XX:MaxMetaspaceSize=512m
   ```

---

### **Issue 5: "withOpacity is deprecated" Warnings**

**What It Is:**
- These are just warnings, not errors
- The app will still run fine
- Will be fixed in future Flutter updates

**To Ignore:**
```powershell
flutter run --no-sound-null-safety
```

---

## **🚀 Build Modes Explained**

### **Debug Mode (Recommended for Development)**
```powershell
flutter run --debug
```
- ✅ **Fast build** (~2-3 minutes first time, ~30s after)
- ✅ **Hot reload** enabled
- ✅ **Better error messages**
- ❌ Larger app size
- ❌ Slower performance

### **Release Mode (For Testing Final App)**
```powershell
flutter run --release
```
- ✅ **Optimized performance**
- ✅ **Smaller app size**
- ❌ **Slower build** (~5-10 minutes)
- ❌ No hot reload
- ❌ Harder to debug

### **Profile Mode (For Performance Testing)**
```powershell
flutter run --profile
```
- Balance between debug and release
- Good for testing animations

---

## **📊 Build Process Timeline**

### **First Build (Cold Start)**
```
1. Gradle Initialization     → 30-60s
2. Dependency Download        → 2-3 min
3. Compilation                → 1-2 min
4. Installation               → 10-20s
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total:                        → 4-6 min
```

### **Subsequent Builds (Warm Start)**
```
1. Gradle Check               → 5-10s
2. Incremental Compile        → 20-30s
3. Installation               → 5-10s
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total:                        → 30-50s
```

---

## **🎯 Recommended Workflow**

### **For Development:**
```powershell
# 1. Start with clean slate
flutter clean
flutter pub get

# 2. Run in debug mode
flutter run --debug

# 3. Make changes and hot reload
# Press 'r' in terminal to hot reload
# Press 'R' to hot restart
# Press 'q' to quit
```

### **For Testing on Device:**
```powershell
# Build and install release APK
flutter build apk --release

# APK location:
# build/app/outputs/flutter-apk/app-release.apk

# Install manually on device
```

---

## **🔍 Debugging Tips**

### **View Detailed Logs:**
```powershell
flutter run -v  # Verbose mode
```

### **Check for Errors:**
```powershell
flutter analyze
```

### **View Connected Devices:**
```powershell
flutter devices
```

### **Clear Everything:**
```powershell
flutter clean
flutter pub get
flutter pub upgrade
```

---

## **📱 Testing the New UI**

### **Screens to Test:**

1. **Splash Screen** (2 seconds)
   - Should show blue gradient
   - Shield icon
   - "Silent Sentinel" text

2. **HealthVue Dashboard**
   - Health score ring animation
   - Glass pill metrics
   - Connection status
   - Emergency SOS button

3. **VitalFlow Screen**
   - Tap "Health Insights" card
   - Check heart rate graph
   - Try time range selector

4. **Guardian Mode**
   - Tap "Safety Mode" card
   - Toggle switches
   - View guardian contacts

5. **Emergency Screens**
   - Long press SOS button
   - Check fall detection alert

---

## **⚡ Performance Tips**

### **If App is Laggy:**

1. **Enable Hardware Acceleration:**
   Already enabled in `AndroidManifest.xml`

2. **Reduce Animation Duration:**
   Edit `lib/utils/glassmorphism_theme.dart`:
   ```dart
   static const Duration standardDuration = Duration(milliseconds: 200);
   ```

3. **Reduce Blur Intensity:**
   Edit `lib/utils/glassmorphism_theme.dart`:
   ```dart
   static const double glassBlur = 15.0;  // Lower = faster
   ```

---

## **🎨 Customization While Testing**

### **Change Theme Colors:**
Edit `lib/utils/glassmorphism_theme.dart`:
```dart
static const Color medicalAzure = Color(0xFF5AC8FA);  // Your color
```

### **Adjust Glass Opacity:**
```dart
static const double glassOpacity = 0.15;  // Lower = more transparent
```

### **Modify Health Score:**
Edit `lib/screens/healthvue_dashboard.dart` in `_calculateHealthScore()` method.

---

## **📞 Still Having Issues?**

### **Check These:**

1. ✅ Phone has Android 8.0+ (Settings → About Phone)
2. ✅ USB Debugging is enabled
3. ✅ Computer is authorized on phone
4. ✅ Flutter is up to date: `flutter upgrade`
5. ✅ Android SDK is installed: `flutter doctor`

### **Nuclear Option (Last Resort):**
```powershell
# Delete everything and start fresh
flutter clean
Remove-Item -Recurse -Force android\.gradle
Remove-Item -Recurse -Force android\app\build
Remove-Item -Recurse -Force build
Remove-Item -Recurse -Force .dart_tool

# Reinstall
flutter pub get
flutter run --debug
```

---

## **✅ Success Checklist**

After successful run, you should see:

- [ ] App installs on phone
- [ ] Splash screen appears (blue gradient)
- [ ] HealthVue dashboard loads
- [ ] Health score ring animates
- [ ] Glass cards have blur effect
- [ ] Navigation works between screens
- [ ] Animations are smooth

---

## **🎉 You're All Set!**

The app should now be running with the premium glassmorphism UI!

**Next Steps:**
1. Test all screens
2. Check sensor data updates
3. Test emergency flows
4. Customize colors if needed
5. Build release APK when ready

---

**Need Help?** Check the documentation:
- `GLASSMORPHISM_UI_GUIDE.md` - Complete UI guide
- `IMPLEMENTATION_SUMMARY.md` - What was built
- `README.md` - Project overview

**Happy Testing! 🚀**
