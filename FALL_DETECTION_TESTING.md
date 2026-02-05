# 🧪 FALL DETECTION - TESTING GUIDE

## 🚀 HOW TO TEST FALL DETECTION

### ✅ STEP 1: Add FallDetectionProvider to main.dart

First, we need to register the provider. Open `lib/main.dart`:

```dart
import 'providers/fall_detection_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SensorProvider()),
        ChangeNotifierProvider(create: (_) => ActivityProvider()),
        ChangeNotifierProvider(create: (_) => FallDetectionProvider()), // ADD THIS
      ],
      child: const MyApp(),
    ),
  );
}
```

**Then hot restart** (press `R` in terminal, not `r`)

---

## 🧪 STEP 2: Add Test Emergency Contacts

Once the Fall Detection card appears on home screen:

1. **Click the 👥 icon** on the Fall Detection card
2. **Add 3 contacts**:
   - Name: Mom
   - Phone: +91 98765 43210
   - Email: mom@example.com
   - Relation: Mother

   - Name: Dad  
   - Phone: +91 98765 43211
   - Email: dad@example.com
   - Relation: Father

   - Name: Sister
   - Phone: +91 98765 43212
   - Email: sister@example.com
   - Relation: Sister

3. **Return to home screen**
   - Card should now show "✅ 3 contact(s) ready"

---

## 🔬 STEP 3: Manual Fall Detection Test

### **Method 1: Simulate High Acceleration** (Recommended)

Add a test button to your home screen:

```dart
// In home_tab.dart, add this to Quick Actions:
ElevatedButton(
  onPressed: () {
    final fallProvider = Provider.of<FallDetectionProvider>(
      context, 
      listen: false
    );
    
    // Simulate a fall
    fallProvider.checkForFall(
      accelX: 0.5,
      accelY: 0.5,
      accelZ: 3.5,  // High Z acceleration (fall!)
      accelMagnitude: 3.6,  // Above threshold (3.0)
      heartRate: 135,  // High heart rate
      spo2: 88,  // Low SpO2
    );
  },
  child: Text('🧪 TEST FALL'),
)
```

### **Method 2: Developer Console** (Quick Test)

In **Chrome DevTools Console** (F12), run:

```javascript
// Find the fall detection provider and trigger test
// This is a quick hack for testing
```

### **Method 3: Real Sensor Data** (Production Test)

Shake the ESP8266 wrist band violently to create >3.0g acceleration!

---

## 📋 EXPECTED RESULTS

### **When Fall is Detected (Confidence > 70%):**

#### **1. Home Screen Card Changes:**
```
FROM:
┌─────────────────────────────────┐
│ 🟢 Fall Detection           👥 │
│    Monitoring Active            │
│ ✅ 3 contact(s) ready           │
└─────────────────────────────────┘

TO:
┌─────────────────────────────────┐
│ 🔴 Fall Detection           👥 │
│    FALL DETECTED!               │
│ ┏━━━━━━━━━━━━━━━━━━━━━━━━━━┓  │
│ ┃ Confidence: 87%          ┃  │
│ ┃ Time: Just now           ┃  │
│ ┗━━━━━━━━━━━━━━━━━━━━━━━━━━┛  │
│ ✅ 3 contacts ready    [30s]   │
└─────────────────────────────────┘
```

#### **2. Full-Screen Alert Appears:**
- 🚨 Pulsing alert icon
- Large countdown: "30, 29, 28..."
- Confidence score: "87%"
- "I'M OK" button (green)
- "Send Alert Now" link

#### **3. Console Shows:**
```
🚨 FALL DETECTED! Confidence: 87.0%
⏱️ Grace period started: 30 seconds
```

---

## 🧪 TEST SCENARIOS

### **Test 1: User Confirms Safety** ✅

**Actions:**
1. Trigger fall test
2. Wait for grace period screen
3. **Tap "I'M OK"**

**Expected:**
- Grace period screen closes
- Home card returns to 🟢 "Monitoring Active"
- Console: "✅ User confirmed safety"
- No emails sent

---

### **Test 2: Send Alert Immediately** 🚨

**Actions:**
1. Trigger fall test
2. Wait for grace period screen
3. **Tap "Send Alert Now"**

**Expected:**
- Screen closes
- Console shows:
  ```
  🚨 NO RESPONSE! Triggering emergency alert...
  📍 Location: 19.0760, 72.8777
  🏥 Nearest Hospital: Lilavati Hospital
  ✅ Alert sent to Mom
  ✅ Alert sent to Dad
  ✅ Alert sent to Sister
  ```
- Home card shows 🟠 "Alert Sent"

---

### **Test 3: No Response (Auto-Alert)** 🚨

**Actions:**
1. Trigger fall test
2. Wait for grace period screen
3. **DO NOTHING for 30 seconds**

**Expected:**
- Countdown: 30 → 29 → 28 → ... → 3 → 2 → 1 → 0
- Screen closes automatically
- Emergency response triggers:
  ```
  🚨 NO RESPONSE! Triggering emergency alert...
  📍 Location: 19.0760, 72.8777
  🧠 Predicted: Severe fall with potential injury
  🏥 Nearest Hospital: Lilavati Hospital
  ✅ Alert sent to Mom (mom@example.com)
  ✅ Alert sent to Dad (dad@example.com)
  ✅ Alert sent to Sister (sister@example.com)
  🚑 AUTO-CALLING AMBULANCE...
  📞 Ambulance call initiated
  ```
- Home card shows 🟠 "Alert Sent" with time

---

### **Test 4: Low Confidence (No Fall)** ✅

**Actions:**
Trigger with LOW values:
```dart
fallProvider.checkForFall(
  accelX: 0.2,
  accelY: 0.2,
  accelZ: 1.0,
  accelMagnitude: 1.0,  // Below threshold
  heartRate: 75,  // Normal
  spo2: 98,  // Normal
);
```

**Expected:**
- NO alert screen
- Home card stays 🟢 "Monitoring Active"
- Console: "🛡️ Fall Confidence: 25% (SAFE)"

---

## 🐛 TROUBLESHOOTING

### **Issue: Fall Detection Card Not Showing**

**Solution:**
1. Check that FallDetectionProvider is in main.dart
2. Hot restart (press `R` in terminal)
3. Check console for errors

### **Issue: "No emergency contacts" Warning**

**Solution:**
1. Click 👥 icon on Fall Detection card
2. Add at least 1 contact
3. Return to home screen

### **Issue: Grace Period Screen Doesn't Appear**

**Solution:**
1. Check confidence score (must be > 70%)
2. Increase acceleration values in test
3. Check console for "FALL DETECTED!" message

### **Issue: Emails Not Sending**

**Solution:**
1. Backend must be running
2. Check backend URL in fall_detection_provider.dart
3. Add email credentials to backend .env
4. For now, check console - emails are simulated

---

## 📊 QUICK TEST CHECKLIST

- [ ] FallDetectionProvider added to main.dart
- [ ] App hot restarted (R)
- [ ] Fall Detection card visible on home screen
- [ ] 3 emergency contacts added
- [ ] Card shows "✅ 3 contact(s) ready"
- [ ] Test button added (or use console)
- [ ] Trigger fall test
- [ ] Grace period screen appears
- [ ] Countdown works (30 → 0)
- [ ] "I'M OK" button works
- [ ] "Send Alert Now" works
- [ ] Auto-alert after 30s works
- [ ] Console shows all steps
- [ ] Home card updates correctly

---

## 🎯 EASIEST WAY TO TEST RIGHT NOW

### **Quick Test Code** (Add to home_tab.dart):

```dart
// Add this button to your Quick Actions section
Widget _buildTestFallButton(BuildContext context) {
  return GlassCard(
    padding: const EdgeInsets.all(20),
    color: const Color(0xFF1A1A1A),
    child: ElevatedButton(
      onPressed: () {
        final fallProvider = Provider.of<FallDetectionProvider>(
          context,
          listen: false,
        );
        
        // Simulate severe fall
        fallProvider.checkForFall(
          accelX: 0.5,
          accelY: 0.5,
          accelZ: 3.8,  // Very high acceleration!
          accelMagnitude: 3.9,  // Above 3.0 threshold
          heartRate: 140,  // Abnormally high
          spo2: 86,  // Low oxygen
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange,
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(CupertinoIcons.lab_flask, size: 24),
          SizedBox(width: 12),
          Text(
            '🧪 TEST FALL DETECTION',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}

// Add to your build method:
_buildTestFallButton(context),
```

**Then:**
1. Hot reload (`r`)
2. Click "🧪 TEST FALL DETECTION" button
3. Grace period screen should appear!
4. Try all 3 options (I'm OK, Send Now, Wait 30s)

---

## ✅ SUCCESS CRITERIA

You'll know it's working when:
1. ✅ Fall Detection card shows on home screen
2. ✅ Test button triggers grace period screen
3. ✅ Countdown timer works (30 → 0)
4. ✅ "I'M OK" closes the alert
5. ✅ Console shows all debug messages
6. ✅ Home card updates to show alert status

---

## 🎉 YOU'RE READY!

Once you see the Fall Detection card on your home screen, you can start testing!

**Next Steps:**
1. Add FallDetectionProvider to main.dart
2. Hot restart
3. Add test contacts
4. Add test button
5. Click test button
6. Watch the magic happen! ✨
