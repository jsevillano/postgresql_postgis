#!/usr/bin/env python3
"""
Script to generate sample geospatial data in CSV format
This data can be imported into PostgreSQL/PostGIS
"""

import csv
import json
from pathlib import Path

def create_cities_csv():
    """Create a CSV file with sample cities data"""
    cities = [
        {'id': 1, 'name': 'New York', 'country': 'USA', 'population': 8335897, 'latitude': 40.7128, 'longitude': -74.0060},
        {'id': 2, 'name': 'London', 'country': 'UK', 'population': 9002488, 'latitude': 51.5074, 'longitude': -0.1278},
        {'id': 3, 'name': 'Paris', 'country': 'France', 'population': 2165423, 'latitude': 48.8566, 'longitude': 2.3522},
        {'id': 4, 'name': 'Tokyo', 'country': 'Japan', 'population': 13960000, 'latitude': 35.6895, 'longitude': 139.6917},
        {'id': 5, 'name': 'Sydney', 'country': 'Australia', 'population': 5312163, 'latitude': -33.8688, 'longitude': 151.2093},
        {'id': 6, 'name': 'Barcelona', 'country': 'Spain', 'population': 1636762, 'latitude': 41.3874, 'longitude': 2.1686},
        {'id': 7, 'name': 'Amsterdam', 'country': 'Netherlands', 'population': 873104, 'latitude': 52.3676, 'longitude': 4.8952},
        {'id': 8, 'name': 'Berlin', 'country': 'Germany', 'population': 3645000, 'latitude': 52.5200, 'longitude': 13.4050},
        {'id': 9, 'name': 'Madrid', 'country': 'Spain', 'population': 3223606, 'latitude': 40.4168, 'longitude': -3.7038},
        {'id': 10, 'name': 'Toronto', 'country': 'Canada', 'population': 2930000, 'latitude': 43.6629, 'longitude': -79.3957},
    ]
    
    output_path = Path(__file__).parent / 'cities.csv'
    with open(output_path, 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=['id', 'name', 'country', 'population', 'latitude', 'longitude'])
        writer.writeheader()
        writer.writerows(cities)
    print(f"Created {output_path}")

def create_poi_csv():
    """Create a CSV file with points of interest"""
    pois = [
        {'id': 1, 'name': 'Statue of Liberty', 'category': 'Monument', 'latitude': 40.6892, 'longitude': -74.0445},
        {'id': 2, 'name': 'Big Ben', 'category': 'Landmark', 'latitude': 51.4975, 'longitude': -0.1246},
        {'id': 3, 'name': 'Eiffel Tower', 'category': 'Monument', 'latitude': 48.8584, 'longitude': 2.2945},
        {'id': 4, 'name': 'Tokyo Tower', 'category': 'Landmark', 'latitude': 35.6586, 'longitude': 139.7454},
        {'id': 5, 'name': 'Sydney Opera House', 'category': 'Cultural', 'latitude': -33.8568, 'longitude': 151.2153},
        {'id': 6, 'name': 'Sagrada Familia', 'category': 'Cultural', 'latitude': 41.4036, 'longitude': 2.1744},
        {'id': 7, 'name': 'Anne Frank House', 'category': 'Museum', 'latitude': 52.3745, 'longitude': 4.8840},
        {'id': 8, 'name': 'Brandenburg Gate', 'category': 'Monument', 'latitude': 52.5163, 'longitude': 13.3773},
        {'id': 9, 'name': 'Prado Museum', 'category': 'Museum', 'latitude': 40.4134, 'longitude': -3.6929},
        {'id': 10, 'name': 'CN Tower', 'category': 'Landmark', 'latitude': 43.6426, 'longitude': -79.3871},
    ]
    
    output_path = Path(__file__).parent / 'poi.csv'
    with open(output_path, 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=['id', 'name', 'category', 'latitude', 'longitude'])
        writer.writeheader()
        writer.writerows(pois)
    print(f"Created {output_path}")

def create_geojson():
    """Create GeoJSON files for the sample data"""
    cities_geojson = {
        "type": "FeatureCollection",
        "features": [
            {"type": "Feature", "properties": {"name": "New York", "country": "USA", "population": 8335897}, "geometry": {"type": "Point", "coordinates": [-74.0060, 40.7128]}},
            {"type": "Feature", "properties": {"name": "London", "country": "UK", "population": 9002488}, "geometry": {"type": "Point", "coordinates": [-0.1278, 51.5074]}},
            {"type": "Feature", "properties": {"name": "Paris", "country": "France", "population": 2165423}, "geometry": {"type": "Point", "coordinates": [2.3522, 48.8566]}},
            {"type": "Feature", "properties": {"name": "Tokyo", "country": "Japan", "population": 13960000}, "geometry": {"type": "Point", "coordinates": [139.6917, 35.6895]}},
            {"type": "Feature", "properties": {"name": "Sydney", "country": "Australia", "population": 5312163}, "geometry": {"type": "Point", "coordinates": [151.2093, -33.8688]}},
        ]
    }
    
    output_path = Path(__file__).parent / 'cities.geojson'
    with open(output_path, 'w') as f:
        json.dump(cities_geojson, f, indent=2)
    print(f"Created {output_path}")

if __name__ == '__main__':
    create_cities_csv()
    create_poi_csv()
    create_geojson()
    print("\nSample data files created successfully!")
