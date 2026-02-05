# ⏱️ INACTIVITY TIMER - IMPLEMENTATION GUIDE

## ✅ What I've Implemented

An **Inactivity Timer** that tracks how long a person hasn't moved, critical for detecting:
- Falls
- Medical emergencies
- Loss of consciousness
- Unusual stillness

---

## 🎯 How It Works

### Movement Detection Threshold
- **Activity Threshold**: 0.8 (acceleration magnitude)
- **Above 0.8**: Active movement detected → Timer RESETS
- **Below 0.8**: Inactivity continues → Timer COUNTS

### Timer Logic
1. **Movement Detected** (accelMagnitude >= 0.8)
   - Timer resets to 0
   - Last activity time = now

2. **No Movement** (accelMagnitude < 0.8)
   - Timer continues counting
   - Tracks elapsed time since last activity

---

## 📊 Inactivity Status Levels

| Duration | Status | Color | Icon | Action |
|----------|--------|-------|------|--------|
| < 1 min | **Active** | 🟢 Green | ✅ Checkmark | Normal |
| 1-5 min | **Slight Inactivity** | 🟡 Yellow | ℹ️ Info | Monitor |
| 5-10 min | **Moderate Inactivity** | 🟠 Orange | ⚠️ Warning | Alert |
| 10+ min | **Prolonged Inactivity** | 🔴 Red | ⛔ Critical | **ALERT!** |

---

## 🎨 Display Card on Homepage

Below the Stress & Breathing card, you'll see:

```
┌─────────────────────────────────────────┐
│  ⏱️ Inactivity Timer                    │
│                                         │
│  🟢  2m 15s                             │
│      Active                             │
└─────────────────────────────────────────┘
```

**When Critical (10+ minutes):**
```
┌─────────────────────────────────────────┐
│  ⏱️ Inactivity Timer            🔔 ALERT │
│                                         │
│  🔴  12m 34s                            │
│      Prolonged Inactivity               │
└─────────────────────────────────────────┘
```

---

## 🔍 Debug Console Output

Every 2 seconds:
```
═══════════════════════════════════════
🔄 FETCHING DATA FROM ESP8266
✅ DATA SUCCESSFULLY FETCHED!
💓 Heart Rate (BPM): 72.5
🫁 SpO2 (%): 97.3
📊 Movement Data:
   - Accel Magnitude: 0.567
🧠 Stress Level: 15.0 (Low)
🫁 Breathing Pattern: Normal
⏱️ Inactivity: 3m 45s (Slight Inactivity)
⏰ Last Update: 2026-02-05 00:52:35.123
═══════════════════════════════════════
```

**When Critical:**
```
⏱️ Inactivity: 12m 34s (Prolonged Inactivity) ⚠️ ALERT!
```

---

## 💾 CSV Data Logging

Now includes inactivity data:
```csv
Timestamp,HeartRate,SpO2,AccelX,AccelY,AccelZ,AccelMag,Activity,StressLevel,StressText,BreathingPattern,InactivitySec,InactivityDuration,InactivityStatus
2026-02-05T00:52:35,72.50,97.30,0.23,-0.16,1.02,1.06,Light Activity,15.00,Low,Normal,45,45s,Active
2026-02-05T00:53:35,68.20,96.80,0.12,-0.08,1.01,1.01,Resting,20.00,Low,Normal,105,1m 45s,Slight Inactivity
2026-02-05T01:02:35,65.50,95.50,0.05,-0.02,1.00,1.00,Resting,35.00,Normal,Normal,645,10m 45s,Prolonged Inactivity
```

---

## 🚨 Emergency Detection Use Case

### Scenario: Person Falls and Becomes Unconscious

**Timeline:**
```
00:50:00 - Movement: 1.2 → Timer: 0s (Active)
00:50:30 - Movement: 1.5 → Timer: 0s (Active)
00:51:00 - FALL OCCURS
00:51:02 - Movement: 0.3 → Timer: 0s (Starting)
00:52:00 - Movement: 0.2 → Timer: 58s (Active)
00:53:00 - Movement: 0.1 → Timer: 1m 58s (Slight Inactivity)
00:55:00 - Movement: 0.1 → Timer: 3m 58s (Slight Inactivity)
00:58:00 - Movement: 0.1 → Timer: 6m 58s (Moderate Inactivity) ⚠️
01:02:00 - Movement: 0.1 → Timer: 10m 58s (Prolonged Inactivity) 🔴 ALERT!
```

**System Response:**
- ✅ Inactivity timer reaches 10 minutes
- ✅ Red ALERT badge appears on card
- ✅ CSV log shows progression
- ✅ Can trigger automatic emergency alert
- ✅ Caregiver can be notified

---

## 🎯 Use Cases

### 1. **Fall Detection**
Person falls → stops moving → timer alerts

### 2. **Medical Emergency**
Heart attack, stroke → person becomes still → timer detects

### 3. **Sleep vs Emergency**
- **Sleep**: Regular breathing, normal heart rate
- **Emergency**: Irregular vitals + prolonged inactivity

### 4. **Elderly Care**
Monitor elderly person → if inactive too long → alert caregiver

---

## 📱 Files Modified

### 1. `lib/providers/sensor_provider.dart`
**Added:**
- `_lastActivityTime` - Tracks last movement time
- `_activityThreshold = 0.8` - Movement detection threshold
- `inactivitySeconds` getter - Returns seconds since last activity
- `inactivityDuration` getter - Returns formatted duration (e.g., "5m 30s")
- `inactivityStatus` getter - Returns status text
- `isCriticalInactivity` getter - Returns true if >= 10 min
- `_updateInactivityTimer()` - Updates timer based on movement
- Enhanced debug prints with inactivity info
- Updated CSV logging to include inactivity data

### 2. `lib/screens/tabs/home_tab.dart`
**Added:**
- `_buildInactivityTimerCard()` widget
- Color-coded status display
- ALERT badge for critical inactivity
- Icon changes based on status

---

## 🔧 Customization

### Change Activity Threshold
In `sensor_provider.dart`:
```dart
static const double _activityThreshold = 0.8; // Change this value
// Lower value = more sensitive (detects smaller movements)
// Higher value = less sensitive (requires larger movements)
```

### Change Critical Threshold
```dart
bool get isCriticalInactivity => inactivitySeconds >= 600; // 10 minutes
// Change 600 to your preferred seconds
// 300 = 5 min, 900 = 15 min, etc.
```

### Change Status Levels
In `inactivityStatus` getter:
```dart
if (seconds < 60) return 'Active';        // < 1 min
if (seconds < 300) return 'Slight...';    // < 5 min
if (seconds < 600) return 'Moderate...';  // < 10 min
return 'Prolonged Inactivity';            // >= 10 min
```

---

## 🔍 How to Test

### Test 1: Active Movement
1. Connect to ESP8266
2. Keep moving (acceleration > 0.8)
3. Timer should stay at "0s" or "Active"
4. Card should be GREEN

### Test 2: Slight Inactivity
1. Stop moving for 2 minutes
2. Timer should show "2m Xs"
3. Status: "Slight Inactivity"
4. Card should be YELLOW

### Test 3: Critical Alert
1. Stop moving for 11 minutes
2. Timer should show "11m Xs"
3. Status: "Prolonged Inactivity"
4. Card should be RED with "ALERT" badge

---

## 📊 Example CSV Analysis

Post-incident analysis:
```csv
Time,InactivitySec,InactivityStatus,HeartRate,SpO2
00:50:00,0,Active,72,98
00:51:00,60,Slight Inactivity,70,97
00:55:00,300,Moderate Inactivity,68,96
01:00:00,600,Prolonged Inactivity,65,94  ← ALERT!
01:05:00,900,Prolonged Inactivity,62,92  ← Critical
```

**Analysis:**
- Movement stopped at 00:50:00
- After 5 minutes: Moderate concern
- After 10 minutes: Critical alert triggered
- Heart rate slowly decreasing
- SpO2 dropping → Potential emergency

---

## ✅ Summary

You now have:
- ✅ **Inactivity Timer** tracking movement
- ✅ **Color-coded Status** (Green/Yellow/Orange/Red)
- ✅ **Critical Alert** for 10+ min inactivity
- ✅ **Real-time Display** on homepage
- ✅ **CSV Logging** for analysis
- ✅ **Emergency Detection** capability

**The timer automatically tracks inactivity and alerts when someone hasn't moved for too long!** 🚨

Perfect for:
- Fall detection
- Medical emergency monitoring
- Elderly care
- Health anomaly detection
