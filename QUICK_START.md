# 🎯 QUICK START GUIDE - Connecting Your ESP8266

## ✅ The "Connect" Button is Ready!

I've added a highly visible **Connect** button directly to your dashboard.

---

## 📱 HOW TO CONNECT

### 1. Reload the App
Wait for the app to reload (press `r` in the terminal if needed).

### 2. Look at the Top of the Dashboard
You will see a red banner that says **"System Offline"** right below your name.

### 3. Tap the "Connect" Button
Inside that red banner, there is now a white **Connect** button. Tap it!

### 4. Enter Your ESP8266 IP
A dark-themed dialog will appear. Enter the IP address shown in your Serial Monitor (e.g., `192.168.1.100` or `172.23.83.177`).

### 5. Tap "Connect"
The app will connect, and the red banner will turn **GREEN** ("System Connected").

---

## 📊 WATCH THE DATA FLOW

Once connected, the values in your dashboard will **automatically update**:

- **Health Score Ring**: Will update based on your vitals.
- **Quick Vitals (Heart Rate & SpO₂)**: Will show real numbers from the ESP8266.
- **System Status**: Will show "System Connected".

---

## 🐛 Troubleshooting

**Q: I still don't see the button?**
A: Make sure you've reloaded the app (`r` or `R` in terminal). The button is in the `HomeTab` file which matches your screenshot.

**Q: Connecting... but nothing happens?**
A: Check your Debug Console. It will show "FETCHING DATA FROM..." messages. If it fails, check if your phone/computer is on the same WiFi as the ESP8266.

**Happy Monitoring!** 🚀
