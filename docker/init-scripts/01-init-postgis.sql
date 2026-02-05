-- 01-init-postgis.sql
-- Initialize PostGIS extension and create initial schema

-- Create PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS postgis_topology;

-- Verify installation
SELECT postgis_full_version();

-- Create a schema for our geospatial data
CREATE SCHEMA IF NOT EXISTS geodata;

-- Create cities table with geospatial data
CREATE TABLE geodata.cities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(100),
    population INT,
    location GEOGRAPHY(POINT, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create an index on the location column for faster queries
CREATE INDEX idx_cities_location ON geodata.cities USING GIST (location);

-- Create regions table with polygon geometry
CREATE TABLE geodata.regions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(100),
    area_sqkm NUMERIC,
    boundary GEOGRAPHY(POLYGON, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create an index on the boundary column
CREATE INDEX idx_regions_boundary ON geodata.regions USING GIST (boundary);

-- Create a table for storing streets/routes
CREATE TABLE geodata.streets (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150),
    street_type VARCHAR(50),
    length_km NUMERIC,
    route GEOGRAPHY(LINESTRING, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_streets_route ON geodata.streets USING GIST (route);

-- Create a points of interest table
CREATE TABLE geodata.points_of_interest (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    category VARCHAR(50),
    description TEXT,
    location GEOGRAPHY(POINT, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_poi_location ON geodata.points_of_interest USING GIST (location);

-- Grant permissions
GRANT ALL PRIVILEGES ON SCHEMA geodata TO postgres;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA geodata TO postgres;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA geodata TO postgres;
