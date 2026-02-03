/*
 * Silent Sentinel - Main Firmware
 * 
 * Multi-modal safety system for fall detection and emergency response
 * Hardware: NodeMCU ESP8266 + MPU6050 + MAX30102 + I2C LCD
 * 
 * Author: Harshad Chavan
 * Version: 1.0.0
 */

#include <ESP8266WiFi.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>
#include <MAX30105.h>
#include <heartRate.h>
#include "config.h"

// ============================================
// Global Objects
// ============================================
Adafruit_MPU6050 mpu;
MAX30105 particleSensor;
LiquidCrystal_I2C lcd(LCD_ADDR, LCD_COLUMNS, LCD_ROWS);

// ============================================
// Global Variables
// ============================================
// Sensor data
float accelX, accelY, accelZ;
float gyroX, gyroY, gyroZ;
float accelMagnitude;
int heartRate = 0;
int spo2 = 0;

// Fall detection state
bool fallDetected = false;
unsigned long fallDetectionTime = 0;
bool fallConfirmed = false;

// Panic button state
bool panicPressed = false;
unsigned long lastPanicTime = 0;

// Heart rate calculation
const byte RATE_SIZE = 4;
byte rates[RATE_SIZE];
byte rateSpot = 0;
long lastBeat = 0;
float beatsPerMinute;
int beatAvg;

// Timing variables
unsigned long lastUpdate = 0;
unsigned long lastDisplayUpdate = 0;
unsigned long bootTime = 0;

// WiFi client
WiFiClient client;

// System status
enum SystemState {
  STATE_INIT,
  STATE_NORMAL,
  STATE_FALL_DETECTED,
  STATE_AEGIS_ACTIVE,
  STATE_ERROR
};
SystemState currentState = STATE_INIT;

// ============================================
// Function Declarations
// ============================================
void setupWiFi();
void setupSensors();
void setupLCD();
void setupPanicButton();
void readMPU6050();
void readMAX30102();
void detectFall();
void checkPanicButton();
void sendDataToThingSpeak();
void updateLCD();
void handleFallEvent();
void handlePanicEvent();
void blinkLED(int times);
void debugPrint(String message);

// ============================================
// Setup Function
// ============================================
void setup() {
  // Initialize serial communication
  Serial.begin(SERIAL_BAUD_RATE);
  delay(100);
  debugPrint("\n\n=== Silent Sentinel Starting ===");
  
  // Initialize LED pin
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, HIGH); // LED off (inverted on NodeMCU)
  
  // Boot delay for sensor stabilization
  debugPrint("Waiting for sensors to stabilize...");
  delay(BOOT_DELAY);
  bootTime = millis();
  
  // Initialize I2C
  Wire.begin(I2C_SDA, I2C_SCL);
  debugPrint("I2C initialized");
  
  // Setup components
  setupLCD();
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Silent Sentinel");
  lcd.setCursor(0, 1);
  lcd.print("Initializing...");
  
  setupWiFi();
  setupSensors();
  setupPanicButton();
  
  // Initialization complete
  currentState = STATE_NORMAL;
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("System Ready");
  delay(2000);
  
  debugPrint("=== Initialization Complete ===\n");
  blinkLED(3);
}

// ============================================
// Main Loop
// ============================================
void loop() {
  unsigned long currentTime = millis();
  
  // Read sensors
  readMPU6050();
  readMAX30102();
  
  // Check for emergency conditions
  detectFall();
  checkPanicButton();
  
  // Send data to ThingSpeak at regular intervals
  if (currentTime - lastUpdate >= UPDATE_INTERVAL) {
    sendDataToThingSpeak();
    lastUpdate = currentTime;
  }
  
  // Update LCD display
  if (currentTime - lastDisplayUpdate >= 500) {
    updateLCD();
    lastDisplayUpdate = currentTime;
  }
  
  // Handle state-specific logic
  switch (currentState) {
    case STATE_FALL_DETECTED:
      if (currentTime - fallDetectionTime >= FALL_CONFIRMATION_TIME) {
        handleFallEvent();
      }
      break;
      
    case STATE_AEGIS_ACTIVE:
      // Aegis mode is handled immediately in checkPanicButton()
      // Return to normal after cooldown
      if (currentTime - lastPanicTime >= AEGIS_COOLDOWN) {
        currentState = STATE_NORMAL;
      }
      break;
      
    default:
      break;
  }
  
  // Small delay to prevent watchdog timeout
  delay(10);
}

// ============================================
// WiFi Setup
// ============================================
void setupWiFi() {
  debugPrint("Connecting to WiFi: " + String(WIFI_SSID));
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("Connecting WiFi");
  
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  
  unsigned long startAttempt = millis();
  while (WiFi.status() != WL_CONNECTED && 
         millis() - startAttempt < WIFI_TIMEOUT_MS) {
    delay(500);
    Serial.print(".");
    digitalWrite(LED_PIN, !digitalRead(LED_PIN)); // Blink LED
  }
  
  digitalWrite(LED_PIN, HIGH); // LED off
  
  if (WiFi.status() == WL_CONNECTED) {
    debugPrint("\nWiFi Connected!");
    debugPrint("IP Address: " + WiFi.localIP().toString());
    lcd.setCursor(0, 1);
    lcd.print("WiFi OK");
    delay(1000);
  } else {
    debugPrint("\nWiFi Connection Failed!");
    lcd.setCursor(0, 1);
    lcd.print("WiFi Failed!");
    currentState = STATE_ERROR;
    delay(2000);
  }
}

// ============================================
// Sensor Setup
// ============================================
void setupSensors() {
  debugPrint("Initializing sensors...");
  
  // Initialize MPU6050
  if (!mpu.begin()) {
    debugPrint("MPU6050 initialization failed!");
    lcd.clear();
    lcd.print("MPU6050 Error!");
    currentState = STATE_ERROR;
    while (1) {
      blinkLED(5);
      delay(1000);
    }
  }
  
  mpu.setAccelerometerRange(MPU6050_RANGE_2_G);
  mpu.setGyroRange(MPU6050_RANGE_250_DEG);
  mpu.setFilterBandwidth(MPU6050_BAND_21_HZ);
  debugPrint("MPU6050 initialized");
  
  // Initialize MAX30102
  if (!particleSensor.begin(Wire, I2C_SPEED_STANDARD)) {
    debugPrint("MAX30102 initialization failed!");
    lcd.clear();
    lcd.print("MAX30102 Error!");
    currentState = STATE_ERROR;
    while (1) {
      blinkLED(5);
      delay(1000);
    }
  }
  
  particleSensor.setup(MAX30102_LED_BRIGHTNESS, MAX30102_SAMPLE_RATE, 
                       MAX30102_PULSE_WIDTH, MAX30102_SAMPLE_RATE, 
                       MAX30102_PULSE_WIDTH);
  particleSensor.setPulseAmplitudeRed(0x0A);
  particleSensor.setPulseAmplitudeGreen(0);
  debugPrint("MAX30102 initialized");
  
  lcd.setCursor(0, 1);
  lcd.print("Sensors OK");
  delay(1000);
}

// ============================================
// LCD Setup
// ============================================
void setupLCD() {
  lcd.init();
  lcd.backlight();
  debugPrint("LCD initialized");
}

// ============================================
// Panic Button Setup
// ============================================
void setupPanicButton() {
  pinMode(PANIC_BUTTON_PIN, INPUT_PULLUP);
  debugPrint("Panic button configured on pin D3");
}

// ============================================
// Read MPU6050 Data
// ============================================
void readMPU6050() {
  sensors_event_t a, g, temp;
  mpu.getEvent(&a, &g, &temp);
  
  accelX = a.acceleration.x / 9.81; // Convert to g
  accelY = a.acceleration.y / 9.81;
  accelZ = a.acceleration.z / 9.81;
  
  gyroX = g.gyro.x * 57.2958; // Convert to degrees/sec
  gyroY = g.gyro.y * 57.2958;
  gyroZ = g.gyro.z * 57.2958;
  
  // Calculate total acceleration magnitude
  accelMagnitude = sqrt(accelX*accelX + accelY*accelY + accelZ*accelZ);
  
  if (DEBUG_MODE && DEBUG_SERIAL) {
    Serial.print("Accel: ");
    Serial.print(accelX, 2); Serial.print(", ");
    Serial.print(accelY, 2); Serial.print(", ");
    Serial.print(accelZ, 2); Serial.print(" | Mag: ");
    Serial.println(accelMagnitude, 2);
  }
}

// ============================================
// Read MAX30102 Data
// ============================================
void readMAX30102() {
  long irValue = particleSensor.getIR();
  
  if (checkForBeat(irValue) == true) {
    long delta = millis() - lastBeat;
    lastBeat = millis();
    
    beatsPerMinute = 60 / (delta / 1000.0);
    
    if (beatsPerMinute < 255 && beatsPerMinute > 20) {
      rates[rateSpot++] = (byte)beatsPerMinute;
      rateSpot %= RATE_SIZE;
      
      beatAvg = 0;
      for (byte x = 0; x < RATE_SIZE; x++) {
        beatAvg += rates[x];
      }
      beatAvg /= RATE_SIZE;
      heartRate = beatAvg;
    }
  }
  
  // Simple SpO2 estimation (simplified - real calculation is more complex)
  if (irValue > 50000) {
    spo2 = 95 + random(0, 5); // Placeholder - implement proper SpO2 calculation
  } else {
    spo2 = 0;
  }
  
  if (DEBUG_MODE && DEBUG_SERIAL && millis() % 2000 < 100) {
    Serial.print("HR: "); Serial.print(heartRate);
    Serial.print(" BPM | SpO2: "); Serial.print(spo2);
    Serial.println("%");
  }
}

// ============================================
// Fall Detection Algorithm
// ============================================
void detectFall() {
  // Check if acceleration magnitude exceeds threshold
  if (accelMagnitude > FALL_ACCEL_THRESHOLD && !fallDetected) {
    fallDetected = true;
    fallDetectionTime = millis();
    currentState = STATE_FALL_DETECTED;
    debugPrint("FALL THRESHOLD EXCEEDED!");
  }
  
  // Check gyroscope for rapid rotation
  float gyroMagnitude = sqrt(gyroX*gyroX + gyroY*gyroY + gyroZ*gyroZ);
  if (gyroMagnitude > FALL_GYRO_THRESHOLD && !fallDetected) {
    fallDetected = true;
    fallDetectionTime = millis();
    currentState = STATE_FALL_DETECTED;
    debugPrint("GYRO THRESHOLD EXCEEDED!");
  }
}

// ============================================
// Check Panic Button
// ============================================
void checkPanicButton() {
  static unsigned long lastDebounceTime = 0;
  static bool lastButtonState = HIGH;
  bool buttonState = digitalRead(PANIC_BUTTON_PIN);
  
  if (buttonState != lastButtonState) {
    lastDebounceTime = millis();
  }
  
  if ((millis() - lastDebounceTime) > PANIC_BUTTON_DEBOUNCE) {
    if (buttonState == LOW && !panicPressed) {
      // Button pressed
      panicPressed = true;
      handlePanicEvent();
    } else if (buttonState == HIGH) {
      panicPressed = false;
    }
  }
  
  lastButtonState = buttonState;
  
  // Also check for jerk gesture (high acceleration spike)
  if (accelMagnitude > JERK_THRESHOLD && 
      millis() - lastPanicTime > AEGIS_COOLDOWN) {
    handlePanicEvent();
  }
}

// ============================================
// Send Data to ThingSpeak
// ============================================
void sendDataToThingSpeak() {
  if (WiFi.status() != WL_CONNECTED) {
    debugPrint("WiFi not connected, skipping update");
    return;
  }
  
  String url = "/update?api_key=" + String(THINGSPEAK_API_KEY);
  url += "&field1=" + String(accelX, 3);
  url += "&field2=" + String(accelY, 3);
  url += "&field3=" + String(accelZ, 3);
  url += "&field4=" + String(gyroX, 2);
  url += "&field5=" + String(gyroY, 2);
  url += "&field6=" + String(gyroZ, 2);
  url += "&field7=" + String(heartRate);
  url += "&field8=" + String(fallDetected ? 1 : 0);
  
  if (client.connect(THINGSPEAK_SERVER, 80)) {
    client.print("GET " + url + " HTTP/1.1\r\n");
    client.print("Host: " + String(THINGSPEAK_SERVER) + "\r\n");
    client.print("Connection: close\r\n\r\n");
    
    debugPrint("Data sent to ThingSpeak");
    digitalWrite(LED_PIN, LOW); // LED on
    delay(100);
    digitalWrite(LED_PIN, HIGH); // LED off
  } else {
    debugPrint("ThingSpeak connection failed");
  }
  
  client.stop();
}

// ============================================
// Update LCD Display
// ============================================
void updateLCD() {
  lcd.clear();
  
  switch (currentState) {
    case STATE_NORMAL:
      lcd.setCursor(0, 0);
      lcd.print("System Stable");
      lcd.setCursor(0, 1);
      lcd.print("HR:");
      lcd.print(heartRate);
      lcd.print(" SpO2:");
      lcd.print(spo2);
      break;
      
    case STATE_FALL_DETECTED:
      lcd.setCursor(0, 0);
      lcd.print("FALL DETECTED!");
      lcd.setCursor(0, 1);
      lcd.print("Alerting...");
      break;
      
    case STATE_AEGIS_ACTIVE:
      lcd.setCursor(0, 0);
      lcd.print("System Stable"); // Discrete display
      lcd.setCursor(0, 1);
      lcd.print("HR:");
      lcd.print(heartRate);
      lcd.print(" SpO2:");
      lcd.print(spo2);
      break;
      
    case STATE_ERROR:
      lcd.setCursor(0, 0);
      lcd.print("SYSTEM ERROR");
      lcd.setCursor(0, 1);
      lcd.print("Check Sensors");
      break;
      
    default:
      break;
  }
}

// ============================================
// Handle Fall Event
// ============================================
void handleFallEvent() {
  debugPrint("=== FALL CONFIRMED ===");
  fallConfirmed = true;
  
  // Send emergency flag to ThingSpeak
  // The backend will detect this and trigger emergency response
  
  blinkLED(10);
  
  // Reset fall detection after monitoring period
  delay(POST_FALL_MONITOR_TIME);
  fallDetected = false;
  fallConfirmed = false;
  currentState = STATE_NORMAL;
}

// ============================================
// Handle Panic Event (Aegis Mode)
// ============================================
void handlePanicEvent() {
  debugPrint("=== AEGIS MODE ACTIVATED ===");
  currentState = STATE_AEGIS_ACTIVE;
  lastPanicTime = millis();
  
  // Send panic signal to ThingSpeak (field8 = 2 for panic)
  if (client.connect(THINGSPEAK_SERVER, 80)) {
    String url = "/update?api_key=" + String(THINGSPEAK_API_KEY);
    url += "&field8=2"; // 2 = Panic mode
    
    client.print("GET " + url + " HTTP/1.1\r\n");
    client.print("Host: " + String(THINGSPEAK_SERVER) + "\r\n");
    client.print("Connection: close\r\n\r\n");
    
    debugPrint("Panic alert sent");
  }
  client.stop();
  
  blinkLED(5);
}

// ============================================
// Blink LED
// ============================================
void blinkLED(int times) {
  for (int i = 0; i < times; i++) {
    digitalWrite(LED_PIN, LOW);
    delay(100);
    digitalWrite(LED_PIN, HIGH);
    delay(100);
  }
}

// ============================================
// Debug Print
// ============================================
void debugPrint(String message) {
  if (DEBUG_MODE && DEBUG_SERIAL) {
    Serial.println("[" + String(millis()) + "] " + message);
  }
}
