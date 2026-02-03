"""
Alert Service
Handles emergency email notifications via Gmail SMTP
"""

import smtplib
import os
import logging
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from datetime import datetime
from services.hospital_service import HospitalService

logger = logging.getLogger(__name__)


class AlertService:
    def __init__(self):
        self.smtp_server = os.getenv('SMTP_SERVER', 'smtp.gmail.com')
        self.smtp_port = int(os.getenv('SMTP_PORT', 587))
        self.smtp_email = os.getenv('SMTP_EMAIL')
        self.smtp_password = os.getenv('SMTP_PASSWORD')
        self.emergency_contacts = [
            os.getenv('EMERGENCY_EMAIL_1'),
            os.getenv('EMERGENCY_EMAIL_2')
        ]
        
        self.hospital_service = HospitalService()
        
        if not self.smtp_email or not self.smtp_password:
            logger.warning("SMTP credentials not configured")
    
    def send_emergency_email(self, location, sensor_data, alert_type='fall', confidence=None):
        """
        Send emergency alert email to all configured contacts
        
        Args:
            location: tuple (latitude, longitude)
            sensor_data: dict with sensor readings
            alert_type: 'fall', 'panic', or 'test'
            confidence: ML confidence score (optional)
        
        Returns:
            bool: Success status
        """
        try:
            latitude, longitude = location
            
            # Generate email content
            subject = self._generate_subject(alert_type)
            body = self._generate_email_body(
                location, sensor_data, alert_type, confidence
            )
            
            # Send to all emergency contacts
            success_count = 0
            for contact in self.emergency_contacts:
                if contact and self._send_email(contact, subject, body):
                    success_count += 1
            
            logger.info(f"Emergency alert sent to {success_count}/{len(self.emergency_contacts)} contacts")
            return success_count > 0
            
        except Exception as e:
            logger.error(f"Error sending emergency email: {str(e)}")
            return False
    
    def _send_email(self, to_email, subject, body):
        """Send individual email via SMTP"""
        try:
            # Create message
            msg = MIMEMultipart('alternative')
            msg['From'] = self.smtp_email
            msg['To'] = to_email
            msg['Subject'] = subject
            
            # Attach HTML body
            html_part = MIMEText(body, 'html')
            msg.attach(html_part)
            
            # Connect to SMTP server
            with smtplib.SMTP(self.smtp_server, self.smtp_port) as server:
                server.starttls()
                server.login(self.smtp_email, self.smtp_password)
                server.send_message(msg)
            
            logger.info(f"Email sent successfully to {to_email}")
            return True
            
        except Exception as e:
            logger.error(f"Failed to send email to {to_email}: {str(e)}")
            return False
    
    def _generate_subject(self, alert_type):
        """Generate email subject based on alert type"""
        subjects = {
            'fall': '🚨 EMERGENCY: Fall Detected - Silent Sentinel Alert',
            'panic': '🚨 EMERGENCY: Panic Button Activated - Silent Sentinel Alert',
            'test': '✅ Test Alert - Silent Sentinel System Check'
        }
        return subjects.get(alert_type, '🚨 EMERGENCY: Silent Sentinel Alert')
    
    def _generate_email_body(self, location, sensor_data, alert_type, confidence):
        """Generate HTML email body with all emergency information"""
        latitude, longitude = location
        timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        
        # Get Google Maps link
        maps_link = f"https://www.google.com/maps?q={latitude},{longitude}"
        
        # Find nearby hospitals
        hospitals = self.hospital_service.find_nearby_hospitals(
            latitude, longitude, 
            int(os.getenv('HOSPITAL_SEARCH_RADIUS', 2000))
        )
        
        # Generate hospital list HTML
        hospital_html = self._generate_hospital_list_html(hospitals)
        
        # Alert type specific content
        alert_messages = {
            'fall': {
                'title': '⚠️ FALL DETECTED',
                'description': 'A fall has been detected by the Silent Sentinel system.',
                'color': '#dc3545'
            },
            'panic': {
                'title': '🆘 PANIC BUTTON ACTIVATED',
                'description': 'The user has activated the emergency panic button (Aegis Mode).',
                'color': '#ff6b6b'
            },
            'test': {
                'title': '✅ TEST ALERT',
                'description': 'This is a test of the Silent Sentinel emergency alert system.',
                'color': '#28a745'
            }
        }
        
        alert_info = alert_messages.get(alert_type, alert_messages['fall'])
        
        # Build HTML email
        html = f"""
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                body {{
                    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
                    line-height: 1.6;
                    color: #333;
                    max-width: 600px;
                    margin: 0 auto;
                    padding: 20px;
                    background-color: #f5f5f5;
                }}
                .container {{
                    background-color: white;
                    border-radius: 10px;
                    padding: 30px;
                    box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                }}
                .header {{
                    background-color: {alert_info['color']};
                    color: white;
                    padding: 20px;
                    border-radius: 8px;
                    text-align: center;
                    margin-bottom: 20px;
                }}
                .header h1 {{
                    margin: 0;
                    font-size: 24px;
                }}
                .alert-box {{
                    background-color: #fff3cd;
                    border-left: 4px solid #ffc107;
                    padding: 15px;
                    margin: 20px 0;
                }}
                .info-section {{
                    margin: 20px 0;
                    padding: 15px;
                    background-color: #f8f9fa;
                    border-radius: 5px;
                }}
                .info-row {{
                    display: flex;
                    justify-content: space-between;
                    padding: 8px 0;
                    border-bottom: 1px solid #dee2e6;
                }}
                .info-label {{
                    font-weight: bold;
                    color: #495057;
                }}
                .info-value {{
                    color: #212529;
                }}
                .button {{
                    display: inline-block;
                    padding: 12px 24px;
                    background-color: #007bff;
                    color: white;
                    text-decoration: none;
                    border-radius: 5px;
                    margin: 10px 5px;
                    font-weight: bold;
                }}
                .button:hover {{
                    background-color: #0056b3;
                }}
                .hospital-list {{
                    margin: 20px 0;
                }}
                .hospital-item {{
                    padding: 12px;
                    margin: 10px 0;
                    background-color: #e7f3ff;
                    border-left: 4px solid #007bff;
                    border-radius: 4px;
                }}
                .hospital-name {{
                    font-weight: bold;
                    color: #0056b3;
                }}
                .hospital-distance {{
                    color: #6c757d;
                    font-size: 14px;
                }}
                .footer {{
                    margin-top: 30px;
                    padding-top: 20px;
                    border-top: 2px solid #dee2e6;
                    text-align: center;
                    color: #6c757d;
                    font-size: 14px;
                }}
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>{alert_info['title']}</h1>
                    <p style="margin: 10px 0 0 0;">{alert_info['description']}</p>
                </div>
                
                <div class="alert-box">
                    <strong>⏰ Time:</strong> {timestamp}<br>
                    <strong>📍 Location:</strong> {latitude:.6f}, {longitude:.6f}
                </div>
                
                <div style="text-align: center; margin: 20px 0;">
                    <a href="{maps_link}" class="button" style="background-color: #28a745;">
                        📍 Open in Google Maps
                    </a>
                </div>
                
                <div class="info-section">
                    <h3 style="margin-top: 0;">📊 Vital Signs</h3>
                    <div class="info-row">
                        <span class="info-label">Heart Rate:</span>
                        <span class="info-value">{sensor_data.get('heart_rate', 'N/A')} BPM</span>
                    </div>
                    <div class="info-row">
                        <span class="info-label">Acceleration:</span>
                        <span class="info-value">
                            X: {sensor_data.get('accel_x', 0):.2f}g, 
                            Y: {sensor_data.get('accel_y', 0):.2f}g, 
                            Z: {sensor_data.get('accel_z', 0):.2f}g
                        </span>
                    </div>
                    {f'<div class="info-row"><span class="info-label">Confidence:</span><span class="info-value">{confidence*100:.1f}%</span></div>' if confidence else ''}
                </div>
                
                {hospital_html}
                
                <div class="footer">
                    <p><strong>Silent Sentinel</strong> - AI-Powered Emergency Response System</p>
                    <p>This is an automated alert. Please respond immediately.</p>
                    <p style="font-size: 12px; color: #999;">
                        If this is a false alarm, please verify the user's safety and update the system.
                    </p>
                </div>
            </div>
        </body>
        </html>
        """
        
        return html
    
    def _generate_hospital_list_html(self, hospitals):
        """Generate HTML for nearby hospitals list"""
        if not hospitals:
            return """
            <div class="info-section">
                <h3>🏥 Nearby Hospitals</h3>
                <p style="color: #6c757d;">No hospitals found in the immediate vicinity.</p>
            </div>
            """
        
        hospital_items = ""
        for hospital in hospitals[:5]:  # Show top 5 closest
            name = hospital.get('name', 'Unknown Hospital')
            distance = hospital.get('distance', 0)
            lat = hospital.get('lat', 0)
            lon = hospital.get('lon', 0)
            
            maps_link = f"https://www.google.com/maps?q={lat},{lon}"
            
            hospital_items += f"""
            <div class="hospital-item">
                <div class="hospital-name">{name}</div>
                <div class="hospital-distance">📍 {distance:.0f}m away</div>
                <a href="{maps_link}" style="color: #007bff; text-decoration: none; font-size: 14px;">
                    Get Directions →
                </a>
            </div>
            """
        
        return f"""
        <div class="info-section">
            <h3 style="margin-top: 0;">🏥 Nearby Hospitals ({len(hospitals)} found)</h3>
            <div class="hospital-list">
                {hospital_items}
            </div>
        </div>
        """
