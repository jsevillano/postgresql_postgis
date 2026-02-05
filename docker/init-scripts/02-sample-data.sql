-- 02-sample-data.sql
-- Insert sample geospatial data

-- Insert sample cities
INSERT INTO geodata.cities (name, country, population, location) VALUES
('New York', 'USA', 8335897, ST_Point(-74.0060, 40.7128, 4326)::geography),
('London', 'UK', 9002488, ST_Point(-0.1278, 51.5074, 4326)::geography),
('Paris', 'France', 2165423, ST_Point(2.3522, 48.8566, 4326)::geography),
('Tokyo', 'Japan', 13960000, ST_Point(139.6917, 35.6895, 4326)::geography),
('Sydney', 'Australia', 5312163, ST_Point(151.2093, -33.8688, 4326)::geography),
('Barcelona', 'Spain', 1636762, ST_Point(2.1686, 41.3874, 4326)::geography),
('Amsterdam', 'Netherlands', 873104, ST_Point(4.8952, 52.3676, 4326)::geography),
('Berlin', 'Germany', 3645000, ST_Point(13.4050, 52.5200, 4326)::geography),
('Madrid', 'Spain', 3223606, ST_Point(-3.7038, 40.4168, 4326)::geography),
('Toronto', 'Canada', 2930000, ST_Point(-79.3957, 43.6629, 4326)::geography);

-- Insert sample regions (simplified polygon boundaries)
INSERT INTO geodata.regions (name, country, area_sqkm, boundary) VALUES
('New York State', 'USA', 141297, 
    ST_Polygon('LINESTRING(-71.87 45.01, -71.87 40.50, -74.95 40.50, -74.95 45.01, -71.87 45.01)', 4326)::geography),
('Île-de-France', 'France', 12012,
    ST_Polygon('LINESTRING(1.40 48.10, 1.40 49.27, 3.55 49.27, 3.55 48.10, 1.40 48.10)', 4326)::geography),
('Greater London', 'UK', 1572,
    ST_Polygon('LINESTRING(-0.85 51.29, -0.85 51.86, 0.28 51.86, 0.28 51.29, -0.85 51.29)', 4326)::geography),
('Tokyo Metropolitan', 'Japan', 13562,
    ST_Polygon('LINESTRING(138.95 34.88, 138.95 36.09, 140.94 36.09, 140.94 34.88, 138.95 34.88)', 4326)::geography),
('New South Wales', 'Australia', 800642,
    ST_Polygon('LINESTRING(140.96 -37.50, 140.96 -28.16, 153.64 -28.16, 153.64 -37.50, 140.96 -37.50)', 4326)::geography);

-- Insert sample streets/routes
INSERT INTO geodata.streets (name, street_type, length_km, route) VALUES
('Fifth Avenue', 'Avenue', 21.9, ST_GeomFromText('LINESTRING(-73.9776 40.7580, -73.9773 40.6450)', 4326)::geography),
('Broadway', 'Street', 32.8, ST_GeomFromText('LINESTRING(-74.0060 40.7128, -73.9773 40.7055)', 4326)::geography),
('Champs-Élysées', 'Avenue', 1.9, ST_GeomFromText('LINESTRING(2.3073 48.8698, 2.3072 48.8703)', 4326)::geography),
('Oxford Street', 'Street', 1.9, ST_GeomFromText('LINESTRING(-0.1409 51.5154, -0.1617 51.5150)', 4326)::geography),
('Gran Vía', 'Street', 5.1, ST_GeomFromText('LINESTRING(-3.7038 40.4168, -3.7035 40.4200)', 4326)::geography);

-- Insert sample points of interest
INSERT INTO geodata.points_of_interest (name, category, description, location) VALUES
('Statue of Liberty', 'Monument', 'Famous monument on Liberty Island', ST_Point(-74.0445, 40.6892, 4326)::geography),
('Big Ben', 'Landmark', 'The Great Bell of the clock at the Palace of Westminster', ST_Point(-0.1246, 51.4975, 4326)::geography),
('Eiffel Tower', 'Monument', 'Iron lattice tower built in 1889', ST_Point(2.2945, 48.8584, 4326)::geography),
('Tokyo Tower', 'Landmark', 'Communications and observation tower', ST_Point(139.7454, 35.6586, 4326)::geography),
('Sydney Opera House', 'Cultural', 'Multi-venue performing arts centre', ST_Point(151.2153, -33.8568, 4326)::geography),
('Sagrada Familia', 'Cultural', 'Basilica in Barcelona', ST_Point(2.1744, 41.4036, 4326)::geography),
('Anne Frank House', 'Museum', 'Museum of the Secret Annex', ST_Point(4.8840, 52.3745, 4326)::geography),
('Brandenburg Gate', 'Monument', 'Historic gate and national symbol', ST_Point(13.3773, 52.5163, 4326)::geography),
('Prado Museum', 'Museum', 'Spanish art museum in Madrid', ST_Point(-3.6929, 40.4134, 4326)::geography),
('CN Tower', 'Landmark', 'Communications and observation tower in Toronto', ST_Point(-79.3871, 43.6426, 4326)::geography);
