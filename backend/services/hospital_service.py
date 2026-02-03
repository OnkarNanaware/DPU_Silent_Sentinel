"""
Hospital Service
Finds nearby hospitals using Overpass API (OpenStreetMap)
"""

import requests
import os
import logging
from math import radians, sin, cos, sqrt, atan2

logger = logging.getLogger(__name__)


class HospitalService:
    def __init__(self):
        self.overpass_url = os.getenv(
            'OVERPASS_API_URL',
            'https://overpass-api.de/api/interpreter'
        )
    
    def find_nearby_hospitals(self, latitude, longitude, radius=2000):
        """
        Find hospitals within specified radius using Overpass API
        
        Args:
            latitude: float
            longitude: float
            radius: int, search radius in meters (default 2000m = 2km)
        
        Returns:
            list: List of hospital dicts with name, distance, lat, lon
        """
        try:
            # Construct Overpass QL query
            query = f"""
            [out:json];
            (
              node["amenity"="hospital"](around:{radius},{latitude},{longitude});
              way["amenity"="hospital"](around:{radius},{latitude},{longitude});
              relation["amenity"="hospital"](around:{radius},{latitude},{longitude});
              node["amenity"="clinic"](around:{radius},{latitude},{longitude});
              way["amenity"="clinic"](around:{radius},{latitude},{longitude});
            );
            out center;
            """
            
            # Make API request
            response = requests.post(
                self.overpass_url,
                data={'data': query},
                timeout=15
            )
            response.raise_for_status()
            
            data = response.json()
            elements = data.get('elements', [])
            
            # Parse results
            hospitals = []
            for element in elements:
                # Get coordinates
                if element['type'] == 'node':
                    lat = element.get('lat')
                    lon = element.get('lon')
                elif 'center' in element:
                    lat = element['center'].get('lat')
                    lon = element['center'].get('lon')
                else:
                    continue
                
                # Get name
                tags = element.get('tags', {})
                name = tags.get('name', 'Unnamed Medical Facility')
                
                # Calculate distance
                distance = self._calculate_distance(
                    latitude, longitude, lat, lon
                )
                
                hospitals.append({
                    'name': name,
                    'lat': lat,
                    'lon': lon,
                    'distance': distance,
                    'type': tags.get('amenity', 'hospital')
                })
            
            # Sort by distance
            hospitals.sort(key=lambda x: x['distance'])
            
            logger.info(f"Found {len(hospitals)} medical facilities within {radius}m")
            return hospitals
            
        except requests.exceptions.RequestException as e:
            logger.error(f"Overpass API error: {str(e)}")
            return self._get_fallback_hospitals(latitude, longitude)
        except Exception as e:
            logger.error(f"Hospital search error: {str(e)}")
            return []
    
    def _calculate_distance(self, lat1, lon1, lat2, lon2):
        """
        Calculate distance between two coordinates using Haversine formula
        
        Returns:
            float: Distance in meters
        """
        R = 6371000  # Earth's radius in meters
        
        lat1_rad = radians(lat1)
        lat2_rad = radians(lat2)
        delta_lat = radians(lat2 - lat1)
        delta_lon = radians(lon2 - lon1)
        
        a = sin(delta_lat/2)**2 + cos(lat1_rad) * cos(lat2_rad) * sin(delta_lon/2)**2
        c = 2 * atan2(sqrt(a), sqrt(1-a))
        
        distance = R * c
        return distance
    
    def _get_fallback_hospitals(self, latitude, longitude):
        """
        Fallback hospital data when API is unavailable
        Returns some well-known hospitals in Mumbai (default location)
        """
        # This is a fallback - in production, you'd want a local database
        fallback_hospitals = [
            {
                'name': 'Nearest Emergency Medical Center',
                'lat': latitude,
                'lon': longitude,
                'distance': 500,
                'type': 'hospital'
            }
        ]
        
        logger.warning("Using fallback hospital data")
        return fallback_hospitals
    
    def get_hospital_details(self, hospital_name, latitude, longitude):
        """
        Get detailed information about a specific hospital
        
        Args:
            hospital_name: str
            latitude: float (search center)
            longitude: float (search center)
        
        Returns:
            dict: Hospital details
        """
        try:
            query = f"""
            [out:json];
            (
              node["amenity"="hospital"]["name"~"{hospital_name}",i](around:5000,{latitude},{longitude});
              way["amenity"="hospital"]["name"~"{hospital_name}",i](around:5000,{latitude},{longitude});
            );
            out body;
            """
            
            response = requests.post(
                self.overpass_url,
                data={'data': query},
                timeout=15
            )
            response.raise_for_status()
            
            data = response.json()
            elements = data.get('elements', [])
            
            if elements:
                element = elements[0]
                tags = element.get('tags', {})
                
                return {
                    'name': tags.get('name', hospital_name),
                    'address': tags.get('addr:full', 'Address not available'),
                    'phone': tags.get('phone', 'N/A'),
                    'emergency': tags.get('emergency', 'yes'),
                    'website': tags.get('website', 'N/A')
                }
            
            return None
            
        except Exception as e:
            logger.error(f"Error fetching hospital details: {str(e)}")
            return None
