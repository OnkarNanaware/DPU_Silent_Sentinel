"""
Machine Learning Service
Handles fall detection using Random Forest classifier
"""

import numpy as np
import pandas as pd
import joblib
import os
import logging
from scipy import stats

logger = logging.getLogger(__name__)


class MLService:
    def __init__(self):
        self.model_path = os.getenv('MODEL_PATH', 'ml/models/fall_detection_model.pkl')
        self.scaler_path = os.getenv('SCALER_PATH', 'ml/models/scaler.pkl')
        self.window_size = int(os.getenv('FEATURE_WINDOW_SIZE', 6))
        
        self.model = None
        self.scaler = None
        
        self._load_model()
    
    def _load_model(self):
        """Load the trained ML model and scaler"""
        try:
            if os.path.exists(self.model_path):
                self.model = joblib.load(self.model_path)
                logger.info(f"Model loaded from {self.model_path}")
            else:
                logger.warning(f"Model file not found: {self.model_path}")
                logger.info("Using rule-based fallback detection")
            
            if os.path.exists(self.scaler_path):
                self.scaler = joblib.load(self.scaler_path)
                logger.info(f"Scaler loaded from {self.scaler_path}")
            else:
                logger.warning(f"Scaler file not found: {self.scaler_path}")
                
        except Exception as e:
            logger.error(f"Error loading model: {str(e)}")
            self.model = None
            self.scaler = None
    
    def is_model_loaded(self):
        """Check if model is successfully loaded"""
        return self.model is not None
    
    def extract_features(self, sensor_data):
        """
        Extract 48 statistical features from sensor window
        
        Features per axis (8 features × 6 axes = 48 total):
        - Mean
        - Standard Deviation
        - Max
        - Min
        - Range (Max - Min)
        - Skewness
        - Kurtosis
        - RMS (Root Mean Square)
        
        Args:
            sensor_data: dict with 'window' containing list of sensor readings
        
        Returns:
            numpy array: 48 features
        """
        try:
            window = sensor_data.get('window', [])
            
            if len(window) < self.window_size:
                logger.warning(f"Insufficient data points: {len(window)} < {self.window_size}")
                # Pad with the last available data
                while len(window) < self.window_size:
                    window.append(window[-1] if window else {
                        'accel_x': 0, 'accel_y': 0, 'accel_z': 0,
                        'gyro_x': 0, 'gyro_y': 0, 'gyro_z': 0
                    })
            
            # Extract time series for each axis
            accel_x = [d['accel_x'] for d in window[-self.window_size:]]
            accel_y = [d['accel_y'] for d in window[-self.window_size:]]
            accel_z = [d['accel_z'] for d in window[-self.window_size:]]
            gyro_x = [d['gyro_x'] for d in window[-self.window_size:]]
            gyro_y = [d['gyro_y'] for d in window[-self.window_size:]]
            gyro_z = [d['gyro_z'] for d in window[-self.window_size:]]
            
            # Calculate features for each axis
            features = []
            for axis_data in [accel_x, accel_y, accel_z, gyro_x, gyro_y, gyro_z]:
                features.extend(self._calculate_axis_features(axis_data))
            
            return np.array(features).reshape(1, -1)
            
        except Exception as e:
            logger.error(f"Feature extraction error: {str(e)}")
            return None
    
    def _calculate_axis_features(self, data):
        """Calculate 8 statistical features for a single axis"""
        data = np.array(data)
        
        features = [
            np.mean(data),                    # Mean
            np.std(data),                     # Standard Deviation
            np.max(data),                     # Maximum
            np.min(data),                     # Minimum
            np.max(data) - np.min(data),      # Range
            stats.skew(data),                 # Skewness
            stats.kurtosis(data),             # Kurtosis
            np.sqrt(np.mean(data**2))         # RMS
        ]
        
        return features
    
    def predict_fall(self, sensor_data):
        """
        Predict if a fall has occurred
        
        Args:
            sensor_data: dict containing sensor readings
        
        Returns:
            tuple: (prediction, confidence)
                - prediction: 1 if fall detected, 0 otherwise
                - confidence: probability score (0-1)
        """
        try:
            # Extract features
            features = self.extract_features(sensor_data)
            
            if features is None:
                return self._fallback_detection(sensor_data)
            
            # Use ML model if available
            if self.model is not None:
                # Scale features if scaler is available
                if self.scaler is not None:
                    features = self.scaler.transform(features)
                
                # Get prediction and probability
                prediction = self.model.predict(features)[0]
                
                # Get probability if available (for confidence)
                if hasattr(self.model, 'predict_proba'):
                    probabilities = self.model.predict_proba(features)[0]
                    confidence = probabilities[1]  # Probability of fall class
                else:
                    confidence = 1.0 if prediction == 1 else 0.0
                
                logger.info(f"ML Prediction: {prediction}, Confidence: {confidence:.3f}")
                return int(prediction), float(confidence)
            
            else:
                # Fallback to rule-based detection
                return self._fallback_detection(sensor_data)
                
        except Exception as e:
            logger.error(f"Prediction error: {str(e)}")
            return self._fallback_detection(sensor_data)
    
    def _fallback_detection(self, sensor_data):
        """
        Rule-based fall detection when ML model is unavailable
        
        Uses simple thresholds on acceleration magnitude and gyroscope
        """
        try:
            # Get latest sensor reading
            accel_x = sensor_data.get('accel_x', 0)
            accel_y = sensor_data.get('accel_y', 0)
            accel_z = sensor_data.get('accel_z', 0)
            gyro_x = sensor_data.get('gyro_x', 0)
            gyro_y = sensor_data.get('gyro_y', 0)
            gyro_z = sensor_data.get('gyro_z', 0)
            
            # Calculate magnitudes
            accel_mag = np.sqrt(accel_x**2 + accel_y**2 + accel_z**2)
            gyro_mag = np.sqrt(gyro_x**2 + gyro_y**2 + gyro_z**2)
            
            # Thresholds
            ACCEL_THRESHOLD = 2.5  # g
            GYRO_THRESHOLD = 200   # deg/s
            
            # Simple rule: high acceleration OR high rotation
            fall_detected = (accel_mag > ACCEL_THRESHOLD) or (gyro_mag > GYRO_THRESHOLD)
            
            # Calculate confidence based on how much thresholds are exceeded
            accel_confidence = min(accel_mag / ACCEL_THRESHOLD, 1.0)
            gyro_confidence = min(gyro_mag / GYRO_THRESHOLD, 1.0)
            confidence = max(accel_confidence, gyro_confidence)
            
            logger.info(f"Fallback Detection: {fall_detected}, Confidence: {confidence:.3f}")
            return int(fall_detected), float(confidence)
            
        except Exception as e:
            logger.error(f"Fallback detection error: {str(e)}")
            return 0, 0.0
    
    def get_feature_importance(self):
        """Get feature importance from the model (if available)"""
        if self.model is not None and hasattr(self.model, 'feature_importances_'):
            return self.model.feature_importances_
        return None
