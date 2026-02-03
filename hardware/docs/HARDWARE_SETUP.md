# 🔧 Silent Sentinel - Hardware Setup Guide

## 📦 Components Checklist

Before starting, ensure you have all the required components:

- [ ] **NodeMCU ESP8266** (1x) - Main microcontroller
- [ ] **MPU6050** (1x) - 6-axis motion sensor (accelerometer + gyroscope)
- [ ] **MAX30102** (1x) - Heart rate and SpO2 sensor
- [ ] **I2C LCD Display 16x2** (1x) - With I2C backpack at address 0x27
- [ ] **Push Button** (1x) - For panic/emergency trigger
- [ ] **Breadboard** (1x) - For prototyping
- [ ] **Jumper Wires** (Male-to-Male, Male-to-Female)
- [ ] **Micro USB Cable** (1x) - For programming and power
- [ ] **3.7V Li-ion Battery** (Optional) - For portable operation
- [ ] **10kΩ Resistor** (1x) - Pull-up resistor for button (optional, NodeMCU has internal pull-up)

## 🔌 Wiring Connections

### I2C Bus Configuration

All three I2C devices (MPU6050, MAX30102, LCD) share the same I2C bus:

```
NodeMCU Pin Layout:
┌─────────────────┐
│   NodeMCU ESP8266│
│                 │
│  D1 (GPIO5) ────┼──── SCL (I2C Clock)
│  D2 (GPIO4) ────┼──── SDA (I2C Data)
│  D3 (GPIO0) ────┼──── Panic Button
│  D4 (GPIO2) ────┼──── Built-in LED (Status)
│  3V3        ────┼──── VCC (All sensors)
│  GND        ────┼──── GND (All sensors)
└─────────────────┘
```

### Detailed Pin Connections

#### 1. MPU6050 (Motion Sensor)
```
MPU6050          NodeMCU
───────          ───────
VCC      ────>   3V3
GND      ────>   GND
SCL      ────>   D1 (GPIO5)
SDA      ────>   D2 (GPIO4)
XDA      ────>   (Leave unconnected)
XCL      ────>   (Leave unconnected)
AD0      ────>   GND (Sets I2C address to 0x68)
INT      ────>   (Leave unconnected, optional)
```

#### 2. MAX30102 (Heart Rate Sensor)
```
MAX30102         NodeMCU
────────         ───────
VIN      ────>   3V3
GND      ────>   GND
SCL      ────>   D1 (GPIO5) - Shared with MPU6050
SDA      ────>   D2 (GPIO4) - Shared with MPU6050
INT      ────>   (Leave unconnected, optional)
```

#### 3. I2C LCD 16x2 (Display)
```
LCD I2C          NodeMCU
───────          ───────
VCC      ────>   3V3 (or 5V if available)
GND      ────>   GND
SCL      ────>   D1 (GPIO5) - Shared with sensors
SDA      ────>   D2 (GPIO4) - Shared with sensors
```

**Note**: Some I2C LCD modules work better with 5V. If your NodeMCU has a VIN pin and you're using USB power, you can connect LCD VCC to VIN for 5V.

#### 4. Panic Button
```
Button           NodeMCU
──────           ───────
Pin 1    ────>   D3 (GPIO0)
Pin 2    ────>   GND
```

**Note**: NodeMCU has an internal pull-up resistor, so no external resistor is needed.

### Complete Breadboard Layout

```
                    NodeMCU ESP8266
                    ┌─────────────┐
                    │   D1   D2   │
                    │   │    │    │
                    └───┼────┼────┘
                        │    │
                     ┌──┴────┴──┐
                     │  I2C Bus │
                     └──┬──┬──┬─┘
                        │  │  │
        ┌───────────────┘  │  └───────────────┐
        │                  │                  │
    ┌───▼───┐         ┌────▼────┐       ┌────▼────┐
    │MPU6050│         │MAX30102 │       │ I2C LCD │
    │ 0x68  │         │  0x57   │       │  0x27   │
    └───────┘         └─────────┘       └─────────┘
```

## 🔍 I2C Address Verification

Before uploading the firmware, verify the I2C addresses of your devices:

### Using Arduino IDE I2C Scanner

1. Open Arduino IDE
2. Go to **File → Examples → Wire → i2c_scanner**
3. Upload to NodeMCU
4. Open Serial Monitor (115200 baud)
5. You should see three addresses:
   - `0x27` - LCD Display
   - `0x57` - MAX30102
   - `0x68` - MPU6050

If addresses are different, update `config.h` accordingly.

## 📝 Step-by-Step Assembly

### Step 1: Prepare the Breadboard
1. Place NodeMCU in the center of the breadboard
2. Ensure both sides have accessible power rails

### Step 2: Connect Power Rails
1. Connect NodeMCU **3V3** to breadboard **positive (+) rail**
2. Connect NodeMCU **GND** to breadboard **negative (-) rail**

### Step 3: Connect I2C Bus
1. Connect **D1 (GPIO5)** to a separate row (this is SCL)
2. Connect **D2 (GPIO4)** to another row (this is SDA)
3. Use jumper wires to create I2C bus lines

### Step 4: Connect MPU6050
1. Place MPU6050 on breadboard
2. Connect:
   - MPU6050 VCC → Positive rail
   - MPU6050 GND → Negative rail
   - MPU6050 SCL → D1 line
   - MPU6050 SDA → D2 line
   - MPU6050 AD0 → GND (sets address to 0x68)

### Step 5: Connect MAX30102
1. Place MAX30102 on breadboard
2. Connect:
   - MAX30102 VIN → Positive rail
   - MAX30102 GND → Negative rail
   - MAX30102 SCL → D1 line (shared)
   - MAX30102 SDA → D2 line (shared)

### Step 6: Connect LCD
1. Place I2C LCD module on breadboard
2. Connect:
   - LCD VCC → Positive rail (or VIN for 5V)
   - LCD GND → Negative rail
   - LCD SCL → D1 line (shared)
   - LCD SDA → D2 line (shared)

### Step 7: Connect Panic Button
1. Place push button on breadboard
2. Connect one pin to **D3 (GPIO0)**
3. Connect other pin to **GND**

### Step 8: Final Check
- [ ] All VCC pins connected to 3V3
- [ ] All GND pins connected to GND
- [ ] All SCL pins connected to D1
- [ ] All SDA pins connected to D2
- [ ] Button connected to D3 and GND
- [ ] No loose connections
- [ ] No short circuits

## 💻 Software Setup

### Step 1: Install Arduino IDE
1. Download from [arduino.cc](https://www.arduino.cc/en/software)
2. Install Arduino IDE 1.8.19 or later

### Step 2: Add ESP8266 Board Support
1. Open Arduino IDE
2. Go to **File → Preferences**
3. In "Additional Board Manager URLs", add:
   ```
   http://arduino.esp8266.com/stable/package_esp8266com_index.json
   ```
4. Go to **Tools → Board → Boards Manager**
5. Search for "esp8266"
6. Install "esp8266 by ESP8266 Community"

### Step 3: Install Required Libraries
Go to **Sketch → Include Library → Manage Libraries** and install:

1. **ESP8266WiFi** (Built-in with ESP8266 board)
2. **Wire** (Built-in)
3. **LiquidCrystal_I2C** by Frank de Brabander
4. **Adafruit MPU6050** by Adafruit
5. **Adafruit Unified Sensor** by Adafruit (dependency)
6. **MAX30105** by SparkFun (for MAX30102)
7. **SparkFun MAX3010x Pulse and Proximity Sensor Library**

### Step 4: Configure WiFi and ThingSpeak
1. Open `hardware/firmware/config.h`
2. Update the following:
   ```cpp
   #define WIFI_SSID "Your_WiFi_Name"
   #define WIFI_PASSWORD "Your_WiFi_Password"
   #define THINGSPEAK_CHANNEL_ID 1234567
   #define THINGSPEAK_API_KEY "YOUR_API_KEY"
   ```

### Step 5: Upload Firmware
1. Connect NodeMCU to computer via USB
2. In Arduino IDE:
   - **Tools → Board** → "NodeMCU 1.0 (ESP-12E Module)"
   - **Tools → Upload Speed** → "115200"
   - **Tools → CPU Frequency** → "80 MHz"
   - **Tools → Flash Size** → "4MB (FS:2MB OTA:~1019KB)"
   - **Tools → Port** → Select your COM port
3. Open `silent_sentinel.ino`
4. Click **Upload** (→ button)
5. Wait for "Done uploading" message

### Step 6: Monitor Serial Output
1. Open **Tools → Serial Monitor**
2. Set baud rate to **115200**
3. You should see:
   ```
   === Silent Sentinel Starting ===
   I2C initialized
   WiFi Connected!
   MPU6050 initialized
   MAX30102 initialized
   LCD initialized
   === Initialization Complete ===
   ```

## 🧪 Testing

### Test 1: I2C Devices
- LCD should light up and show "Silent Sentinel"
- Serial monitor should show all sensors initialized

### Test 2: Motion Detection
- Move the MPU6050 sensor
- Serial monitor should show changing acceleration values
- Try shaking it - values should spike

### Test 3: Heart Rate Sensor
- Place your finger on the MAX30102 sensor
- Hold still for 5-10 seconds
- LCD should show heart rate (may take time to stabilize)

### Test 4: Panic Button
- Press the panic button
- Serial monitor should show "AEGIS MODE ACTIVATED"
- LED should blink

### Test 5: ThingSpeak Upload
- Wait 1-2 minutes
- Go to your ThingSpeak channel
- You should see data appearing in the charts

## 🔧 Troubleshooting

### LCD Not Displaying
- **Check I2C address**: Run I2C scanner, update `LCD_ADDR` in config.h
- **Check contrast**: Adjust potentiometer on I2C backpack
- **Check power**: Ensure VCC is connected properly
- **Try 5V**: Some LCDs need 5V instead of 3.3V

### MPU6050 Not Detected
- **Check wiring**: Verify SCL/SDA connections
- **Check AD0 pin**: Should be connected to GND for address 0x68
- **Check power**: Ensure 3.3V is stable
- **Try different I2C speed**: Add `Wire.setClock(100000);` in setup

### MAX30102 Not Working
- **Finger placement**: Cover sensor completely, don't press too hard
- **Wait time**: Takes 5-10 seconds to get stable reading
- **Check wiring**: Verify I2C connections
- **Brightness**: Adjust `MAX30102_LED_BRIGHTNESS` in config.h

### WiFi Connection Failed
- **Check credentials**: Verify SSID and password
- **Signal strength**: Move closer to router
- **2.4GHz only**: ESP8266 doesn't support 5GHz WiFi
- **Special characters**: Avoid special characters in password

### ThingSpeak Upload Failing
- **API Key**: Verify Write API Key is correct
- **Channel ID**: Verify Channel ID matches
- **Rate limit**: ThingSpeak free tier allows 1 update per 15 seconds
- **Internet**: Check if NodeMCU has internet access

## 🔋 Battery Operation (Optional)

To make the device portable:

1. **Get a 3.7V Li-ion battery** (18650 recommended)
2. **Use a battery holder with protection circuit**
3. **Connect**:
   - Battery (+) → NodeMCU VIN
   - Battery (-) → NodeMCU GND
4. **Add a switch** between battery and VIN for power control

**Warning**: Always use batteries with protection circuits to prevent over-discharge!

## 📸 Sensor Placement for Wearable

For actual wearable use:

1. **MPU6050**: Mount on wrist or chest for best fall detection
2. **MAX30102**: Must be in contact with skin (wrist or finger)
3. **LCD**: Position for easy viewing
4. **Button**: Easy to reach in emergency

## 🎯 Next Steps

Once hardware is working:

1. ✅ Verify all sensors are reading correctly
2. ✅ Confirm data is uploading to ThingSpeak
3. ✅ Set up the Flask backend (see `backend/README.md`)
4. ✅ Configure the Flutter mobile app
5. ✅ Test the complete system end-to-end

## 📞 Support

If you encounter issues:
1. Check Serial Monitor for error messages
2. Verify all connections match this guide
3. Run I2C scanner to confirm addresses
4. Check ThingSpeak channel for data

---

**Happy Building! 🛡️**
