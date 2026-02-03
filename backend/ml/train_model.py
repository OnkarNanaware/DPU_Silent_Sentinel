"""
Fall Detection Model Training Script

This script trains a Random Forest classifier for fall detection
using 48 statistical features extracted from 6-axis motion data.
"""

import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split, cross_val_score
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score
import joblib
import os
from scipy import stats

# Create directories
os.makedirs('models', exist_ok=True)
os.makedirs('../data/processed', exist_ok=True)


def generate_synthetic_data(n_samples=10000):
    """
    Generate synthetic fall detection data for demonstration
    
    In production, replace this with real sensor data from:
    - Fall simulation experiments
    - Daily activity recordings
    - Public fall detection datasets (e.g., SisFall, MobiFall)
    """
    print("Generating synthetic training data...")
    
    data = []
    labels = []
    
    # Generate normal activity data (70% of dataset)
    for _ in range(int(n_samples * 0.7)):
        # Normal walking/standing: low acceleration, low rotation
        sample = {
            'accel_x': np.random.normal(0, 0.3),
            'accel_y': np.random.normal(0, 0.3),
            'accel_z': np.random.normal(1.0, 0.2),  # Gravity
            'gyro_x': np.random.normal(0, 20),
            'gyro_y': np.random.normal(0, 20),
            'gyro_z': np.random.normal(0, 20),
        }
        data.append(sample)
        labels.append(0)  # Not a fall
    
    # Generate fall data (30% of dataset)
    for _ in range(int(n_samples * 0.3)):
        # Fall: high acceleration spike, high rotation
        sample = {
            'accel_x': np.random.normal(0, 1.5) + np.random.choice([-3, 3]),
            'accel_y': np.random.normal(0, 1.5) + np.random.choice([-3, 3]),
            'accel_z': np.random.normal(0, 1.5) + np.random.choice([-3, 3]),
            'gyro_x': np.random.normal(0, 100) + np.random.choice([-250, 250]),
            'gyro_y': np.random.normal(0, 100) + np.random.choice([-250, 250]),
            'gyro_z': np.random.normal(0, 100) + np.random.choice([-250, 250]),
        }
        data.append(sample)
        labels.append(1)  # Fall detected
    
    return pd.DataFrame(data), np.array(labels)


def create_windows(data, labels, window_size=6, overlap=0.5):
    """
    Create sliding windows from time series data
    
    Args:
        data: DataFrame with sensor readings
        labels: Array of labels
        window_size: Number of samples per window
        overlap: Overlap ratio (0-1)
    
    Returns:
        List of windows and corresponding labels
    """
    print(f"Creating windows (size={window_size}, overlap={overlap})...")
    
    windows = []
    window_labels = []
    
    step = int(window_size * (1 - overlap))
    
    for i in range(0, len(data) - window_size + 1, step):
        window = data.iloc[i:i+window_size]
        window_label = int(np.max(labels[i:i+window_size]))  # 1 if any fall in window
        
        windows.append(window)
        window_labels.append(window_label)
    
    print(f"Created {len(windows)} windows")
    return windows, np.array(window_labels)


def extract_features(window):
    """
    Extract 48 statistical features from a window
    
    Features per axis (8 × 6 = 48):
    - Mean, Std, Max, Min, Range, Skewness, Kurtosis, RMS
    """
    features = []
    
    for column in ['accel_x', 'accel_y', 'accel_z', 'gyro_x', 'gyro_y', 'gyro_z']:
        values = window[column].values
        
        features.extend([
            np.mean(values),
            np.std(values),
            np.max(values),
            np.min(values),
            np.max(values) - np.min(values),
            stats.skew(values),
            stats.kurtosis(values),
            np.sqrt(np.mean(values**2))
        ])
    
    return features


def prepare_features(windows):
    """Extract features from all windows"""
    print("Extracting features from windows...")
    
    feature_matrix = []
    for window in windows:
        features = extract_features(window)
        feature_matrix.append(features)
    
    return np.array(feature_matrix)


def train_model(X_train, y_train, X_test, y_test):
    """
    Train Random Forest classifier
    """
    print("\nTraining Random Forest classifier...")
    
    # Initialize model with optimized hyperparameters
    model = RandomForestClassifier(
        n_estimators=100,
        max_depth=20,
        min_samples_split=5,
        min_samples_leaf=2,
        random_state=42,
        n_jobs=-1,
        verbose=1
    )
    
    # Train model
    model.fit(X_train, y_train)
    
    # Evaluate
    print("\n=== Model Evaluation ===")
    
    # Training accuracy
    train_pred = model.predict(X_train)
    train_acc = accuracy_score(y_train, train_pred)
    print(f"Training Accuracy: {train_acc*100:.2f}%")
    
    # Test accuracy
    test_pred = model.predict(X_test)
    test_acc = accuracy_score(y_test, test_pred)
    print(f"Test Accuracy: {test_acc*100:.2f}%")
    
    # Cross-validation
    cv_scores = cross_val_score(model, X_train, y_train, cv=5)
    print(f"Cross-Validation Accuracy: {cv_scores.mean()*100:.2f}% (+/- {cv_scores.std()*100:.2f}%)")
    
    # Detailed metrics
    print("\n=== Classification Report ===")
    print(classification_report(y_test, test_pred, target_names=['Normal', 'Fall']))
    
    print("\n=== Confusion Matrix ===")
    print(confusion_matrix(y_test, test_pred))
    
    # Feature importance
    print("\n=== Top 10 Most Important Features ===")
    feature_names = []
    for axis in ['accel_x', 'accel_y', 'accel_z', 'gyro_x', 'gyro_y', 'gyro_z']:
        for stat in ['mean', 'std', 'max', 'min', 'range', 'skew', 'kurt', 'rms']:
            feature_names.append(f"{axis}_{stat}")
    
    importances = model.feature_importances_
    indices = np.argsort(importances)[::-1][:10]
    
    for i, idx in enumerate(indices):
        print(f"{i+1}. {feature_names[idx]}: {importances[idx]:.4f}")
    
    return model


def main():
    """Main training pipeline"""
    print("="*60)
    print("Silent Sentinel - Fall Detection Model Training")
    print("="*60)
    
    # Generate or load data
    data, labels = generate_synthetic_data(n_samples=50000)
    print(f"\nDataset: {len(data)} samples")
    print(f"Falls: {np.sum(labels)} ({np.sum(labels)/len(labels)*100:.1f}%)")
    print(f"Normal: {len(labels) - np.sum(labels)} ({(1-np.sum(labels)/len(labels))*100:.1f}%)")
    
    # Create windows
    windows, window_labels = create_windows(data, labels, window_size=6, overlap=0.5)
    
    # Extract features
    X = prepare_features(windows)
    y = window_labels
    
    print(f"\nFeature matrix shape: {X.shape}")
    print(f"Labels shape: {y.shape}")
    
    # Split data
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    print(f"\nTraining set: {len(X_train)} samples")
    print(f"Test set: {len(X_test)} samples")
    
    # Scale features
    print("\nScaling features...")
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # Train model
    model = train_model(X_train_scaled, y_train, X_test_scaled, y_test)
    
    # Save model and scaler
    print("\n=== Saving Model ===")
    model_path = 'models/fall_detection_model.pkl'
    scaler_path = 'models/scaler.pkl'
    
    joblib.dump(model, model_path)
    joblib.dump(scaler, scaler_path)
    
    print(f"Model saved to: {model_path}")
    print(f"Scaler saved to: {scaler_path}")
    
    # Save feature names for reference
    feature_names = []
    for axis in ['accel_x', 'accel_y', 'accel_z', 'gyro_x', 'gyro_y', 'gyro_z']:
        for stat in ['mean', 'std', 'max', 'min', 'range', 'skew', 'kurt', 'rms']:
            feature_names.append(f"{axis}_{stat}")
    
    with open('models/feature_names.txt', 'w') as f:
        f.write('\n'.join(feature_names))
    
    print("\n" + "="*60)
    print("Training Complete!")
    print("="*60)


if __name__ == '__main__':
    main()
