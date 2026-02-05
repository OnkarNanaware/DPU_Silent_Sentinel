from flask import Blueprint, request, jsonify
from datetime import datetime
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
import os

fall_detection_bp = Blueprint('fall_detection', __name__)

# Email configuration
SMTP_SERVER = 'smtp.gmail.com'
SMTP_PORT = 587
SENDER_EMAIL = os.getenv('SENDER_EMAIL', 'your-email@gmail.com')
SENDER_PASSWORD = os.getenv('SENDER_PASSWORD', 'your-app-password')

@fall_detection_bp.route('/api/alert/fall', methods=['POST'])
def send_fall_alert():
    """
    Send emergency fall alert email to emergency contact
    """
    try:
        data = request.json
        
        # Extract data
        to_email = data.get('to_email')
        to_name = data.get('to_name')
        user_name = data.get('user_name')
        latitude = data.get('latitude')
        longitude = data.get('longitude')
        location_address = data.get('location_address', 'Unknown location')
        fall_confidence = data.get('fall_confidence', 0)
        predicted_incident = data.get('predicted_incident', 'Fall detected')
        nearest_hospital = data.get('nearest_hospital', 'Not available')
        hospital_phone = data.get('hospital_phone', 'Not available')
        timestamp = data.get('timestamp', datetime.now().isoformat())
        
        # Create email
        message = MIMEMultipart('alternative')
        message['Subject'] = f'🚨 EMERGENCY ALERT - {user_name} Has Fallen'
        message['From'] = SENDER_EMAIL
        message['To'] = to_email
        
        # Create HTML email body
        html_body = f"""
        <!DOCTYPE html>
        <html>
        <head>
            <style>
                body {{
                    font-family: Arial, sans-serif;
                    line-height: 1.6;
                    color: #333;
                    max-width: 600px;
                    margin: 0 auto;
                    padding: 20px;
                }}
                .header {{
                    background: linear-gradient(135deg, #ff4444 0%, #cc0000 100%);
                    color: white;
                    padding: 30px;
                    text-align: center;
                    border-radius: 10px 10px 0 0;
                }}
                .header h1 {{
                    margin: 0;
                    font-size: 28px;
                }}
                .alert-icon {{
                    font-size: 48px;
                    margin-bottom: 10px;
                }}
                .content {{
                    background: #ffffff;
                    padding: 30px;
                    border: 2px solid #ff4444;
                    border-top: none;
                }}
                .section {{
                    margin-bottom: 25px;
                    padding: 15px;
                    background: #f9f9f9;
                    border-left: 4px solid #ff4444;
                    border-radius: 4px;
                }}
                .section-title {{
                    font-weight: bold;
                    font-size: 18px;
                    color: #ff4444;
                    margin-bottom: 10px;
                }}
                .info-row {{
                    margin: 8px 0;
                }}
                .label {{
                    font-weight: bold;
                    color: #666;
                }}
                .value {{
                    color: #333;
                }}
                .critical {{
                    background: #fff5f5;
                    border-left-color: #cc0000;
                }}
                .map-link {{
                    display: inline-block;
                    background: #4285f4;
                    color: white;
                    padding: 12px 24px;
                    text-decoration: none;
                    border-radius: 5px;
                    margin: 10px 0;
                }}
                .map-link:hover {{
                    background: #3367d6;
                }}
                .footer {{
                    text-align: center;
                    padding: 20px;
                    background: #f9f9f9;
                    border-radius: 0 0 10px 10px;
                    font-size: 12px;
                    color: #666;
                }}
                .cta {{
                    background: #ff4444;
                    color: white;
                    padding: 15px;
                    text-align: center;
                    font-size: 18px;
                    font-weight: bold;
                    border-radius: 5px;
                    margin: 20px 0;
                }}
            </style>
        </head>
        <body>
            <div class="header">
                <div class="alert-icon">🚨</div>
                <h1>EMERGENCY ALERT</h1>
                <p style="margin: 10px 0 0 0; font-size: 16px;">{user_name} has experienced a fall</p>
            </div>
            
            <div class="content">
                <div class="cta">
                    ⚠️ IMMEDIATE ACTION REQUIRED ⚠️
                </div>
                
                <p>Dear {to_name},</p>
                
                <p>This is an automated emergency alert from Silent Sentinel Health Monitoring System.</p>
                
                <div class="section critical">
                    <div class="section-title">📊 Fall Detection Details</div>
                    <div class="info-row">
                        <span class="label">Confidence Level:</span>
                        <span class="value">{fall_confidence:.1f}%</span>
                    </div>
                    <div class="info-row">
                        <span class="label">Time of Incident:</span>
                        <span class="value">{timestamp}</span>
                    </div>
                    <div class="info-row">
                        <span class="label">Predicted Assessment:</span>
                        <span class="value">{predicted_incident}</span>
                    </div>
                </div>
                
                <div class="section">
                    <div class="section-title">📍 Location Information</div>
                    <div class="info-row">
                        <span class="label">Address:</span>
                        <span class="value">{location_address}</span>
                    </div>
                    <div class="info-row">
                        <span class="label">GPS Coordinates:</span>
                        <span class="value">{latitude}, {longitude}</span>
                    </div>
                    <div style="text-align: center; margin-top: 15px;">
                        <a href="https://www.google.com/maps?q={latitude},{longitude}" class="map-link" target="_blank">
                            🗺️ Open in Google Maps
                        </a>
                    </div>
                </div>
                
                <div class="section">
                    <div class="section-title">🏥 Nearest Hospital</div>
                    <div class="info-row">
                        <span class="label">Hospital Name:</span>
                        <span class="value">{nearest_hospital}</span>
                    </div>
                    <div class="info-row">
                        <span class="label">Emergency Contact:</span>
                        <span class="value">{hospital_phone}</span>
                    </div>
                </div>
                
                <div class="cta" style="background: #4CAF50;">
                    Please contact {user_name} or emergency services immediately
                </div>
                
                <p style="margin-top: 20px;">
                    <strong>What to do:</strong>
                </p>
                <ol>
                    <li>Try calling {user_name} immediately</li>
                    <li>If no response, contact emergency services (911/108)</li>
                    <li>Provide them with the location coordinates above</li>
                    <li>Consider going to the location if nearby</li>
                </ol>
            </div>
            
            <div class="footer">
                <p>This is an automated alert from <strong>Silent Sentinel</strong></p>
                <p>Health Monitoring & Fall Detection System</p>
                <p style="margin-top: 10px; font-size: 10px;">
                    If you received this in error, please contact support immediately.
                </p>
            </div>
        </body>
        </html>
        """
        
        # Attach HTML part
        html_part = MIMEText(html_body, 'html')
        message.attach(html_part)
        
        # Send email
        with smtplib.SMTP(SMTP_SERVER, SMTP_PORT) as server:
            server.starttls()
            server.login(SENDER_EMAIL, SENDER_PASSWORD)
            server.sendmail(SENDER_EMAIL, to_email, message.as_string())
        
        # Log the alert
        print(f"✅ Fall alert sent to {to_name} ({to_email})")
        print(f"   User: {user_name}, Confidence: {fall_confidence}%, Location: {latitude},{longitude}")
        
        return jsonify({
            'success': True,
            'message': 'Fall alert sent successfully',
            'timestamp': datetime.now().isoformat()
        }), 200
        
    except Exception as e:
        print(f"❌ Error sending fall alert: {str(e)}")
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500


@fall_detection_bp.route('/api/nearest-hospital', methods=['GET'])
def find_nearest_hospital():
    """
    Find nearest hospital based on GPS coordinates
    TODO: Integrate with Google Places API
    """
    try:
        lat = float(request.args.get('lat', 0))
        lng = float(request.args.get('lng', 0))
        
        # TODO: Replace with actual Google Places API call
        # For now, return mock data
        hospital_data = {
            'name': 'Lilavati Hospital & Research Centre',
            'distance': '2.3 km',
            'phone': '+91 22 2640 5000',
            'address': 'A-791, Bandra Reclamation, Bandra West, Mumbai, Maharashtra 400050',
            'latitude': 19.065,
            'longitude': 72.833,
            'emergency_number': '108',
            'ambulance_available': True
        }
        
        return jsonify(hospital_data), 200
        
    except Exception as e:
        print(f"❌ Error finding hospital: {str(e)}")
        return jsonify({
            'error': str(e)
        }), 500


@fall_detection_bp.route('/api/predict-incident', methods=['POST'])
def predict_incident():
    """
    Use ML model to predict incident severity and type
    TODO: Integrate with trained ML model
    """
    try:
        data = request.json
        
        fall_confidence = data.get('fall_confidence', 0)
        heart_rate = data.get('heart_rate', 0)
        spo2 = data.get('spo2', 0)
        accel_magnitude = data.get('accel_magnitude', 0)
        inactivity_seconds = data.get('inactivity_seconds', 0)
        stress_level = data.get('stress_level', 0)
        
        # TODO: Load and use actual ML model
        # from joblib import load
        # model = load('models/fall_incident_model.pkl')
        # prediction = model.predict([[features]])
        
        # For now, use rule-based prediction
        severity = 'Moderate'
        incident_type = ''
        risk_factors = []
        
        if fall_confidence > 90:
            severity = 'Critical'
            incident_type = 'Severe fall with potential head trauma'
            risk_factors.append('Extremely high impact detected')
        elif fall_confidence > 75:
            severity = 'High'
            incident_type = 'Significant fall with potential injury'
            risk_factors.append('High impact fall')
        else:
            severity = 'Moderate'
            incident_type = 'Fall detected, minor injury possible'
        
        if heart_rate > 120 or heart_rate < 50:
            risk_factors.append('Abnormal heart rate')
            
        if spo2 < 92:
            risk_factors.append('Low blood oxygen')
            severity = 'Critical'
            
        if inactivity_seconds > 600:
            risk_factors.append('Prolonged inactivity (unconscious?)')
            severity = 'Critical'
            
        if stress_level > 75:
            risk_factors.append('High stress levels detected')
        
        prediction = {
            'predicted_incident': incident_type,
            'severity': severity,
            'risk_factors': risk_factors,
            'requires_ambulance': severity in ['Critical', 'High'],
            'confidence_score': fall_confidence,
            'timestamp': datetime.now().isoformat()
        }
        
        return jsonify(prediction), 200
        
    except Exception as e:
        print(f"❌ Error predicting incident: {str(e)}")
        return jsonify({
            'error': str(e)
        }), 500


# Register blueprint in main app
def init_fall_detection_routes(app):
    """
    Initialize fall detection routes
    Call this from your main Flask app:
    
    from routes.fall_detection import init_fall_detection_routes
    init_fall_detection_routes(app)
    """
    app.register_blueprint(fall_detection_bp)
    print("✅ Fall Detection routes initialized")
