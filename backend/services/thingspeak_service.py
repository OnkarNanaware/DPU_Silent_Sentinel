"""
ThingSpeak Service
Handles all interactions with ThingSpeak IoT platform
"""

import requests
import os
import logging
from datetime import datetime

logger = logging.getLogger(__name__)


class ThingSpeakService:
    def __init__(self):
        self.channel_id = os.getenv('THINGSPEAK_CHANNEL_ID')
        self.read_api_key = os.getenv('THINGSPEAK_READ_API_KEY')
        self.write_api_key = os.getenv('THINGSPEAK_WRITE_API_KEY')
        self.base_url = 'https://api.thingspeak.com'
        
        if not self.channel_id or not self.read_api_key:
            logger.warning("ThingSpeak credentials not configured")
    
    def get_latest_data(self, results=6):
        """
        Fetch the latest sensor data from ThingSpeak
        
        Args:
            results: Number of recent entries to fetch (default 6 for windowing)
        
        Returns:
            dict: Parsed sensor data with keys:
                - accel_x, accel_y, accel_z
                - gyro_x, gyro_y, gyro_z
                - heart_rate
                - panic_mode (0=normal, 1=fall, 2=panic)
                - timestamp
        """
        try:
            url = f"{self.base_url}/channels/{self.channel_id}/feeds.json"
            params = {
                'api_key': self.read_api_key,
                'results': results
            }
            
            response = requests.get(url, params=params, timeout=10)
            response.raise_for_status()
            
            data = response.json()
            feeds = data.get('feeds', [])
            
            if not feeds:
                logger.warning("No feeds available from ThingSpeak")
                return None
            
            # Parse the data into structured format
            parsed_data = []
            for feed in feeds:
                entry = {
                    'accel_x': float(feed.get('field1', 0)),
                    'accel_y': float(feed.get('field2', 0)),
                    'accel_z': float(feed.get('field3', 0)),
                    'gyro_x': float(feed.get('field4', 0)),
                    'gyro_y': float(feed.get('field5', 0)),
                    'gyro_z': float(feed.get('field6', 0)),
                    'heart_rate': int(feed.get('field7', 0)),
                    'panic_mode': int(feed.get('field8', 0)),
                    'timestamp': feed.get('created_at')
                }
                parsed_data.append(entry)
            
            # Return the most recent entry with historical window
            result = parsed_data[-1].copy()
            result['window'] = parsed_data  # Include all entries for ML
            
            logger.info(f"Fetched {len(parsed_data)} entries from ThingSpeak")
            return result
            
        except requests.exceptions.RequestException as e:
            logger.error(f"ThingSpeak API error: {str(e)}")
            return None
        except Exception as e:
            logger.error(f"Error parsing ThingSpeak data: {str(e)}")
            return None
    
    def get_gps_data(self, channel_b_id=None):
        """
        Fetch GPS data from ThingSpeak Channel B (if configured)
        
        Args:
            channel_b_id: Optional separate channel ID for GPS data
        
        Returns:
            tuple: (latitude, longitude) or None
        """
        try:
            # Use separate channel for GPS if provided
            channel = channel_b_id or self.channel_id
            
            url = f"{self.base_url}/channels/{channel}/feeds/last.json"
            params = {'api_key': self.read_api_key}
            
            response = requests.get(url, params=params, timeout=10)
            response.raise_for_status()
            
            data = response.json()
            
            # Assuming GPS data is in field1 (lat) and field2 (lon)
            latitude = float(data.get('field1', 0))
            longitude = float(data.get('field2', 0))
            
            if latitude != 0 and longitude != 0:
                return (latitude, longitude)
            
            return None
            
        except Exception as e:
            logger.error(f"Error fetching GPS data: {str(e)}")
            return None
    
    def write_data(self, **fields):
        """
        Write data to ThingSpeak channel
        
        Args:
            **fields: Field values (field1, field2, etc.)
        
        Returns:
            bool: Success status
        """
        try:
            url = f"{self.base_url}/update"
            params = {'api_key': self.write_api_key}
            params.update(fields)
            
            response = requests.get(url, params=params, timeout=10)
            response.raise_for_status()
            
            entry_id = response.text
            if entry_id != '0':
                logger.info(f"Data written to ThingSpeak, entry ID: {entry_id}")
                return True
            else:
                logger.warning("ThingSpeak write failed (returned 0)")
                return False
                
        except Exception as e:
            logger.error(f"Error writing to ThingSpeak: {str(e)}")
            return False
    
    def get_channel_status(self):
        """
        Get channel information and status
        
        Returns:
            dict: Channel metadata
        """
        try:
            url = f"{self.base_url}/channels/{self.channel_id}.json"
            params = {'api_key': self.read_api_key}
            
            response = requests.get(url, params=params, timeout=10)
            response.raise_for_status()
            
            return response.json()
            
        except Exception as e:
            logger.error(f"Error fetching channel status: {str(e)}")
            return None
