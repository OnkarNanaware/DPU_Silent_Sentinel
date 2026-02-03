"""
Silent Sentinel - Backend API
Flask application for fall detection ML inference and emergency response
"""

from flask import Flask, jsonify, request
from flask_cors import CORS
from dotenv import load_dotenv
import os
import logging
from datetime import datetime

# Import custom modules
from services.thingspeak_service import ThingSpeakService
from services.ml_service import MLService
from services.alert_service import AlertService
from services.hospital_service import HospitalService

# Load environment variables
load_dotenv()

# Initialize Flask app
app = Flask(__name__)
CORS(app)

# Configure logging
logging.basicConfig(
    level=getattr(logging, os.getenv('LOG_LEVEL', 'INFO')),
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize services
thingspeak_service = ThingSpeakService()
ml_service = MLService()
alert_service = AlertService()
hospital_service = HospitalService()

# Global state
last_alert_time = None
alert_count = 0


@app.route('/')
def index():
    """Health check endpoint"""
    return jsonify({
        'status': 'online',
        'service': 'Silent Sentinel Backend',
        'version': '1.0.0',
        'timestamp': datetime.now().isoformat()
    })


@app.route('/api/health', methods=['GET'])
def health_check():
    """Detailed health check"""
    try:
        # Check if ML model is loaded
        model_status = ml_service.is_model_loaded()
        
        return jsonify({
            'status': 'healthy',
            'services': {
                'thingspeak': 'connected',
                'ml_model': 'loaded' if model_status else 'not loaded',
                'alert_system': 'ready',
                'hospital_locator': 'ready'
            },
            'timestamp': datetime.now().isoformat()
        }), 200
    except Exception as e:
        logger.error(f"Health check failed: {str(e)}")
        return jsonify({
            'status': 'unhealthy',
            'error': str(e)
        }), 500


@app.route('/api/monitor', methods=['GET'])
def monitor_sensor_data():
    """
    Main monitoring endpoint - fetches data from ThingSpeak,
    performs ML inference, and triggers alerts if necessary
    """
    try:
        # Fetch latest sensor data from ThingSpeak
        sensor_data = thingspeak_service.get_latest_data()
        
        if not sensor_data:
            return jsonify({
                'status': 'no_data',
                'message': 'No sensor data available'
            }), 404
        
        # Check for manual panic trigger (field8 = 2)
        if sensor_data.get('panic_mode', 0) == 2:
            logger.warning("PANIC MODE ACTIVATED!")
            handle_panic_alert(sensor_data)
            return jsonify({
                'status': 'panic_detected',
                'action': 'emergency_alert_sent'
            })
        
        # Perform ML inference for fall detection
        prediction, confidence = ml_service.predict_fall(sensor_data)
        
        logger.info(f"Fall prediction: {prediction}, Confidence: {confidence:.2f}")
        
        response = {
            'status': 'success',
            'timestamp': datetime.now().isoformat(),
            'sensor_data': sensor_data,
            'prediction': {
                'fall_detected': bool(prediction),
                'confidence': float(confidence)
            }
        }
        
        # Trigger alert if fall detected with high confidence
        if prediction and confidence >= float(os.getenv('FALL_CONFIDENCE_THRESHOLD', 0.7)):
            if should_send_alert():
                handle_fall_alert(sensor_data, confidence)
                response['action'] = 'emergency_alert_sent'
            else:
                response['action'] = 'alert_suppressed_cooldown'
        
        return jsonify(response), 200
        
    except Exception as e:
        logger.error(f"Monitoring error: {str(e)}")
        return jsonify({
            'status': 'error',
            'message': str(e)
        }), 500


@app.route('/api/predict', methods=['POST'])
def predict():
    """
    Direct prediction endpoint for testing
    Accepts sensor data and returns fall prediction
    """
    try:
        data = request.get_json()
        
        if not data:
            return jsonify({
                'status': 'error',
                'message': 'No data provided'
            }), 400
        
        prediction, confidence = ml_service.predict_fall(data)
        
        return jsonify({
            'status': 'success',
            'prediction': {
                'fall_detected': bool(prediction),
                'confidence': float(confidence)
            },
            'timestamp': datetime.now().isoformat()
        }), 200
        
    except Exception as e:
        logger.error(f"Prediction error: {str(e)}")
        return jsonify({
            'status': 'error',
            'message': str(e)
        }), 500


@app.route('/api/hospitals', methods=['GET'])
def find_hospitals():
    """
    Find nearby hospitals based on GPS coordinates
    Query params: lat, lon, radius (optional, default 2000m)
    """
    try:
        lat = request.args.get('lat', type=float)
        lon = request.args.get('lon', type=float)
        radius = request.args.get('radius', default=2000, type=int)
        
        if lat is None or lon is None:
            return jsonify({
                'status': 'error',
                'message': 'Missing lat or lon parameters'
            }), 400
        
        hospitals = hospital_service.find_nearby_hospitals(lat, lon, radius)
        
        return jsonify({
            'status': 'success',
            'count': len(hospitals),
            'hospitals': hospitals,
            'search_params': {
                'latitude': lat,
                'longitude': lon,
                'radius_meters': radius
            }
        }), 200
        
    except Exception as e:
        logger.error(f"Hospital search error: {str(e)}")
        return jsonify({
            'status': 'error',
            'message': str(e)
        }), 500


@app.route('/api/alert/test', methods=['POST'])
def test_alert():
    """Test alert system with dummy data"""
    try:
        test_data = {
            'latitude': 19.0760,
            'longitude': 72.8777,
            'heart_rate': 75,
            'timestamp': datetime.now().isoformat()
        }
        
        alert_service.send_emergency_email(
            location=(test_data['latitude'], test_data['longitude']),
            sensor_data=test_data,
            alert_type='test'
        )
        
        return jsonify({
            'status': 'success',
            'message': 'Test alert sent'
        }), 200
        
    except Exception as e:
        logger.error(f"Test alert error: {str(e)}")
        return jsonify({
            'status': 'error',
            'message': str(e)
        }), 500


def handle_fall_alert(sensor_data, confidence):
    """Handle fall detection alert"""
    global last_alert_time, alert_count
    
    logger.warning(f"FALL DETECTED! Confidence: {confidence:.2f}")
    
    # Get GPS coordinates (from ThingSpeak Channel B or default)
    latitude = sensor_data.get('latitude', 19.0760)  # Default: Mumbai
    longitude = sensor_data.get('longitude', 72.8777)
    
    # Send emergency alert
    alert_service.send_emergency_email(
        location=(latitude, longitude),
        sensor_data=sensor_data,
        alert_type='fall',
        confidence=confidence
    )
    
    # Update alert tracking
    last_alert_time = datetime.now()
    alert_count += 1


def handle_panic_alert(sensor_data):
    """Handle panic button alert (Aegis mode)"""
    global last_alert_time, alert_count
    
    logger.warning("PANIC BUTTON ACTIVATED (AEGIS MODE)!")
    
    # Get GPS coordinates
    latitude = sensor_data.get('latitude', 19.0760)
    longitude = sensor_data.get('longitude', 72.8777)
    
    # Send emergency alert
    alert_service.send_emergency_email(
        location=(latitude, longitude),
        sensor_data=sensor_data,
        alert_type='panic'
    )
    
    # Update alert tracking
    last_alert_time = datetime.now()
    alert_count += 1


def should_send_alert():
    """Check if alert should be sent based on cooldown and rate limiting"""
    global last_alert_time, alert_count
    
    cooldown = int(os.getenv('ALERT_COOLDOWN_SECONDS', 300))
    max_alerts = int(os.getenv('MAX_ALERTS_PER_HOUR', 5))
    
    # Check cooldown
    if last_alert_time:
        time_since_last = (datetime.now() - last_alert_time).total_seconds()
        if time_since_last < cooldown:
            logger.info(f"Alert suppressed - cooldown active ({time_since_last:.0f}s)")
            return False
    
    # Check rate limit
    if alert_count >= max_alerts:
        logger.warning(f"Alert suppressed - rate limit reached ({alert_count} alerts)")
        return False
    
    return True


@app.errorhandler(404)
def not_found(error):
    return jsonify({
        'status': 'error',
        'message': 'Endpoint not found'
    }), 404


@app.errorhandler(500)
def internal_error(error):
    return jsonify({
        'status': 'error',
        'message': 'Internal server error'
    }), 500


if __name__ == '__main__':
    port = int(os.getenv('PORT', 5000))
    debug = os.getenv('DEBUG', 'True') == 'True'
    
    logger.info(f"Starting Silent Sentinel Backend on port {port}")
    logger.info(f"Debug mode: {debug}")
    
    app.run(host='0.0.0.0', port=port, debug=debug)
