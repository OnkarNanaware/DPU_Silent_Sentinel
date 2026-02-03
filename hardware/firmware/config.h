/*
 * Silent Sentinel - Hardware Configuration
 * 
 * This file contains all hardware-specific configurations including:
 * - WiFi credentials
 * - ThingSpeak API keys
 * - I2C addresses
 * - Pin definitions
 * - Sensor thresholds
 */

#ifndef CONFIG_H
#define CONFIG_H

// ============================================
// WiFi Configuration
// ============================================
#define WIFI_SSID "Harshad"           // Replace with your WiFi name
#define WIFI_PASSWORD "harshad1"   // Replace with your WiFi password
#define WIFI_TIMEOUT_MS 20000                // 20 seconds timeout

// ============================================
// ThingSpeak Configuration
// ============================================
#define THINGSPEAK_CHANNEL_ID 3249133        // Replace with your Channel ID
#define THINGSPEAK_API_KEY "75MHEVN29TC7MEUK"    // Replace with your Write API Key
#define THINGSPEAK_SERVER "api.thingspeak.com"
#define UPDATE_INTERVAL 1000                 // Send data every 1 second (1000ms)

// ============================================
// I2C Pin Configuration (NodeMCU ESP8266)
// ============================================
#define I2C_SDA D2  // GPIO4
#define I2C_SCL D1  // GPIO5

// ============================================
// I2C Device Addresses
// ============================================
#define MPU6050_ADDR 0x68    // MPU6050 accelerometer/gyroscope
#define MAX30102_ADDR 0x57   // MAX30102 heart rate sensor
#define LCD_ADDR 0x27        // I2C LCD display

// ============================================
// GPIO Pin Definitions
// ============================================
#define PANIC_BUTTON_PIN D3  // GPIO0 - Panic button with internal pull-up
#define LED_PIN D4           // GPIO2 - Built-in LED for status indication

// ============================================
// LCD Configuration
// ============================================
#define LCD_COLUMNS 16
#define LCD_ROWS 2

// ============================================
// MPU6050 Sensor Configuration
// ============================================
#define MPU6050_ACCEL_RANGE 2   // ±2g range
#define MPU6050_GYRO_RANGE 250  // ±250°/s range
#define ACCEL_SCALE 16384.0     // LSB/g for ±2g range
#define GYRO_SCALE 131.0        // LSB/(°/s) for ±250°/s range

// ============================================
// Fall Detection Thresholds
// ============================================
#define FALL_ACCEL_THRESHOLD 2.5      // g-force threshold for fall detection
#define FALL_GYRO_THRESHOLD 200.0     // degrees/sec threshold
#define FALL_CONFIRMATION_TIME 500    // ms to confirm fall after threshold exceeded
#define POST_FALL_MONITOR_TIME 5000   // ms to monitor after fall

// ============================================
// MAX30102 Configuration
// ============================================
#define MAX30102_LED_BRIGHTNESS 50    // LED brightness (0-255)
#define MAX30102_SAMPLE_RATE 100      // Samples per second
#define MAX30102_PULSE_WIDTH 411      // LED pulse width in μs
#define HEART_RATE_SAMPLES 4          // Number of samples to average

// ============================================
// Health Monitoring Thresholds
// ============================================
#define HEART_RATE_MIN 40             // BPM - Below this triggers alert
#define HEART_RATE_MAX 120            // BPM - Above this triggers high stress
#define HEART_RATE_CRITICAL 140       // BPM - Critical threshold
#define SPO2_MIN 90                   // % - Below this triggers alert

// ============================================
// Aegis Mode (Women's Safety) Configuration
// ============================================
#define PANIC_BUTTON_DEBOUNCE 50      // ms debounce time
#define JERK_THRESHOLD 3.5            // g-force for jerk gesture detection
#define JERK_DURATION 200             // ms duration for jerk pattern
#define AEGIS_COOLDOWN 5000           // ms cooldown between alerts

// ============================================
// System Configuration
// ============================================
#define SERIAL_BAUD_RATE 115200       // Serial monitor baud rate
#define WATCHDOG_TIMEOUT 8000         // ms - System watchdog timer
#define BOOT_DELAY 2000               // ms - Delay after boot for sensor init

// ============================================
// Debug Configuration
// ============================================
#define DEBUG_MODE true               // Set to false in production
#define DEBUG_SERIAL true             // Print debug info to Serial
#define DEBUG_LCD false               // Show debug info on LCD

// ============================================
// Data Transmission Configuration
// ============================================
#define MAX_RETRY_ATTEMPTS 3          // Number of retry attempts for failed transmissions
#define RETRY_DELAY 2000              // ms between retry attempts
#define BUFFER_SIZE 512               // Size of data buffer

#endif // CONFIG_H
