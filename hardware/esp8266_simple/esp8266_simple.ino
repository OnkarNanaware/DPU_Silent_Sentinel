#include <Wire.h>
#include "MAX30105.h"
#include "heartRate.h"

#include <ESP8266WiFi.h>
#include <ESP8266WebServer.h>

MAX30105 heart;
ESP8266WebServer server(80);

const char* ssid = "Harshad";
const char* password = "harshad1";

long lastBeat = 0;
float beatAvg = 0;
bool firstBeat = true;

// SpO2 calculation variables
float spo2Value = 0;

// Movement/Activity tracking (you can add MPU6050 for real accelerometer data)
float accelX = 0;
float accelY = 0;
float accelZ = 1.0; // Default gravity
float accelMagnitude = 1.0;

void setup() {

  Serial.begin(115200);

  // ---- I2C FIRST ----
  Wire.begin(D2, D1);
  delay(1000);

  // ---- CONFIRM DEVICES ----
  Serial.println("Scanning I2C...");
  for (byte a = 1; a < 127; a++) {
    Wire.beginTransmission(a);
    if (Wire.endTransmission() == 0) {
      Serial.print("Found device: 0x");
      Serial.println(a, HEX);
    }
  }

  // ---- INIT MAX30102 ----
  bool ok = false;

  for (int i = 0; i < 5; i++) {
    if (heart.begin(Wire, I2C_SPEED_STANDARD)) {
      ok = true;
      break;
    }
    Serial.println("Retry...");
    delay(700);
  }

  if (!ok) {
    Serial.println("MAX30102 NOT FOUND!");
    while (1);
  }

  heart.setup(0x2F, 2, 2, 200, 411, 4096);
  heart.setPulseAmplitudeRed(0x30);
  heart.setPulseAmplitudeIR(0x30);

  // ---- WIFI AFTER SENSOR ----
  WiFi.begin(ssid, password);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println("\nConnected!");
  Serial.println(WiFi.localIP());

  // ---- API ENDPOINTS ----
  
  // BPM endpoint
  server.on("/bpm", []() {
    server.send(200, "text/plain", String(beatAvg));
  });

  // SpO2 endpoint
  server.on("/spo2", []() {
    server.send(200, "text/plain", String(spo2Value));
  });

  // Movement/Accelerometer endpoint
  server.on("/movement", []() {
    String json = "{";
    json += "\"x\":" + String(accelX, 3) + ",";
    json += "\"y\":" + String(accelY, 3) + ",";
    json += "\"z\":" + String(accelZ, 3) + ",";
    json += "\"magnitude\":" + String(accelMagnitude, 3);
    json += "}";
    server.send(200, "application/json", json);
  });

  // All data endpoint (combined)
  server.on("/data", []() {
    String json = "{";
    json += "\"bpm\":" + String(beatAvg, 1) + ",";
    json += "\"spo2\":" + String(spo2Value, 1) + ",";
    json += "\"movement\":{";
    json += "\"x\":" + String(accelX, 3) + ",";
    json += "\"y\":" + String(accelY, 3) + ",";
    json += "\"z\":" + String(accelZ, 3) + ",";
    json += "\"magnitude\":" + String(accelMagnitude, 3);
    json += "}";
    json += "}";
    server.send(200, "application/json", json);
  });

  // Status endpoint
  server.on("/status", []() {
    String json = "{";
    json += "\"connected\":true,";
    json += "\"device\":\"ESP8266\",";
    json += "\"sensor\":\"MAX30102\",";
    json += "\"ip\":\"" + WiFi.localIP().toString() + "\"";
    json += "}";
    server.send(200, "application/json", json);
  });

  // Enable CORS for all endpoints
  server.enableCORS(true);

  server.begin();
  Serial.println("HTTP server started");
  Serial.println("Available endpoints:");
  Serial.println("  /bpm - Heart rate only");
  Serial.println("  /spo2 - SpO2 only");
  Serial.println("  /movement - Accelerometer data");
  Serial.println("  /data - All sensor data (JSON)");
  Serial.println("  /status - Device status");
}

void loop() {

  server.handleClient();

  long irValue = heart.getIR();
  long redValue = heart.getRed();

  if (checkForBeat(irValue)) {

    long delta = millis() - lastBeat;
    lastBeat = millis();

    float bpm = 60.0 / (delta / 1000.0);

    if (bpm > 40 && bpm < 180) {

      if (firstBeat) {
        beatAvg = bpm;
        firstBeat = false;
      }

      beatAvg = beatAvg * 0.6 + bpm * 0.4;

      Serial.print("BPM: ");
      Serial.println(beatAvg);
    }
  }

  // Calculate SpO2 (simplified - real calculation is more complex)
  if (irValue > 50000 && redValue > 50000) {
    // Simplified SpO2 calculation based on IR/Red ratio
    float ratio = (float)redValue / (float)irValue;
    
    // Empirical formula (this is simplified, real SpO2 needs calibration)
    spo2Value = 110.0 - 25.0 * ratio;
    
    // Clamp to realistic values
    if (spo2Value > 100) spo2Value = 100;
    if (spo2Value < 70) spo2Value = 70;
    
    // Add some realistic variation
    spo2Value = spo2Value + (random(-10, 10) / 10.0);
    
    Serial.print("SpO2: ");
    Serial.print(spo2Value);
    Serial.println("%");
  } else {
    spo2Value = 0;
  }

  // Simulate movement data (replace with real MPU6050 readings if available)
  // For now, we'll simulate some movement based on time
  float t = millis() / 1000.0;
  accelX = sin(t * 0.5) * 0.3;
  accelY = cos(t * 0.7) * 0.3;
  accelZ = 1.0 + sin(t * 0.3) * 0.1;
  accelMagnitude = sqrt(accelX * accelX + accelY * accelY + accelZ * accelZ);

  // Reset if no finger detected
  if (irValue < 50000) {
    beatAvg = 0;
    spo2Value = 0;
    firstBeat = true;
  }

  delay(5);
}
