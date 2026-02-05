# PostgreSQL/PostGIS Terminal Command Reference

This file contains commonly used terminal commands for working with PostgreSQL and PostGIS.

## Docker Commands

### Start Services
```bash
cd docker/
docker compose up -d
```

### Stop Services
```bash
cd docker/
docker compose down
```

### Check Status
```bash
cd docker/
docker compose ps
```

### View Logs
```bash
cd docker/
docker compose logs -f postgres  # Follow postgres logs
docker compose logs postgres     # View postgres logs
docker compose logs pgadmin      # View pgadmin logs
```

### Execute Commands in Container
```bash
# Connect to PostgreSQL directly in container
docker compose exec postgres psql -U postgres

# Connect to specific database
docker compose exec postgres psql -U postgres -d geodata

# Run a single SQL command
docker compose exec postgres psql -U postgres -d geodata -c "SELECT COUNT(*) FROM geodata.cities;"
```

## PSQL Commands (PostgreSQL Command Line)

### Connection
```bash
# Basic connection
psql -h localhost -U postgres

# Connect to specific database
psql -h localhost -U postgres -d geodata

# With password (you'll be prompted)
psql -h localhost -U postgres -d geodata

# Avoid password prompt (use PGPASSWORD)
PGPASSWORD=postgres psql -h localhost -U postgres -d geodata

# Non-interactive (execute command and exit)
psql -h localhost -U postgres -d geodata -c "SELECT NOW();"

# Execute from SQL file
psql -h localhost -U postgres -d geodata -f script.sql

# Execute with output to file
psql -h localhost -U postgres -d geodata -c "SELECT * FROM geodata.cities;" > output.txt
```

### Once Connected to PSQL

```sql
-- List all databases
\l

-- List all schemas
\dn

-- Connect to database
\c geodata

-- List tables in current schema
\dt

-- List tables in specific schema
\dt geodata.*

-- Describe table structure
\d tablename
\d+ tablename  -- More detailed

-- List all columns in a table
\d geodata.cities

-- List views
\dv

-- List indexes
\di

-- Show table sizes
\db+

-- Show database size
SELECT pg_size_pretty(pg_database_size('geodata'));

-- Show all users
\du

-- Show user permissions
\dp geodata.*

-- Execute file
\i /path/to/file.sql

-- Show command history
\s

-- Save results to file
\o output.txt

-- Quit
\q

-- Help
\h
\h SELECT  -- Help for specific command
```

## Basic SQL Queries

### Database Information
```sql
-- Check PostgreSQL version
SELECT version();

-- Check PostGIS version
SELECT postgis_full_version();

-- List all tables in geodata schema
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'geodata';

-- Get row count for all tables
SELECT 
    tablename,
    (SELECT count(*) FROM tablename) as rows
FROM pg_tables
WHERE schemaname = 'geodata';

-- Get database size
SELECT pg_size_pretty(pg_database_size('geodata'));

-- Get table size
SELECT 
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
FROM pg_tables
WHERE schemaname = 'geodata'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

### Querying Data
```sql
-- Show all cities
SELECT * FROM geodata.cities;

-- Show first 5 cities
SELECT * FROM geodata.cities LIMIT 5;

-- Show cities with population over 5 million
SELECT name, country, population 
FROM geodata.cities 
WHERE population > 5000000;

-- Count cities by country
SELECT country, COUNT(*) 
FROM geodata.cities 
GROUP BY country 
ORDER BY COUNT(*) DESC;

-- Show cities ordered by population
SELECT name, country, population 
FROM geodata.cities 
ORDER BY population DESC;

-- Average population by country
SELECT country, AVG(population) 
FROM geodata.cities 
GROUP BY country;
```

### Geospatial Queries
```sql
-- Show all points of interest
SELECT * FROM geodata.points_of_interest LIMIT 5;

-- Distance from Paris to other cities (in km)
SELECT 
    name, 
    country,
    ST_Distance(
        location, 
        ST_Point(2.3522, 48.8566, 4326)::geography
    ) / 1000 as distance_km
FROM geodata.cities
ORDER BY distance_km
LIMIT 10;

-- Find cities within 2000 km of New York
SELECT 
    name,
    country,
    ST_Distance(
        location,
        ST_Point(-74.0060, 40.7128, 4326)::geography
    ) / 1000 as distance_km
FROM geodata.cities
WHERE ST_DWithin(
    location,
    ST_Point(-74.0060, 40.7128, 4326)::geography,
    2000000  -- 2000 km in meters
)
ORDER BY distance_km;

-- Get coordinates (longitude, latitude) of cities
SELECT 
    name,
    ST_X(location::geometry) as longitude,
    ST_Y(location::geometry) as latitude
FROM geodata.cities;

-- Check if point is within a region
SELECT 
    p.name as poi,
    r.name as region
FROM geodata.points_of_interest p
CROSS JOIN geodata.regions r
WHERE ST_Contains(r.boundary::geometry, p.location::geometry)
LIMIT 5;

-- Get area of regions in different units
SELECT 
    name,
    ST_Area(boundary) as area_sq_meters,
    ST_Area(boundary) / 1000000 as area_sq_kilometers
FROM geodata.regions
ORDER BY area_sq_kilometers DESC;
```

### Creating Tables and Inserting Data
```sql
-- Create a simple table
CREATE TABLE geodata.test_data (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    location GEOGRAPHY(POINT, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert a point
INSERT INTO geodata.test_data (name, location) 
VALUES ('Test Location', ST_Point(0.0, 0.0, 4326)::geography);

-- Insert multiple points
INSERT INTO geodata.test_data (name, location) VALUES
    ('Location 1', ST_Point(1.0, 1.0, 4326)::geography),
    ('Location 2', ST_Point(2.0, 2.0, 4326)::geography),
    ('Location 3', ST_Point(3.0, 3.0, 4326)::geography);

-- Update a record
UPDATE geodata.test_data 
SET name = 'Updated Location' 
WHERE id = 1;

-- Delete records
DELETE FROM geodata.test_data WHERE id = 1;

-- Drop table
DROP TABLE geodata.test_data;
```

### Indexes and Performance
```sql
-- Create index on location
CREATE INDEX idx_test_location ON geodata.test_data USING GIST (location);

-- List all indexes
SELECT * FROM pg_indexes WHERE schemaname = 'geodata';

-- Get index size
SELECT 
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid)) as size
FROM pg_stat_user_indexes
WHERE schemaname = 'geodata';

-- Analyze query performance
EXPLAIN ANALYZE
SELECT name FROM geodata.cities WHERE country = 'USA';

-- Rebuild indexes
REINDEX INDEX idx_cities_location;
```

### Data Export/Import
```sql
-- Export data to CSV
COPY (SELECT * FROM geodata.cities) 
TO '/tmp/cities.csv' 
WITH (FORMAT csv, HEADER);

-- Export specific columns
COPY (SELECT name, country, population FROM geodata.cities) 
TO '/tmp/cities_subset.csv' 
WITH (FORMAT csv, HEADER, QUOTE '"', ESCAPE '\\');

-- Import from CSV
COPY geodata.test_data (name, population) 
FROM '/tmp/data.csv' 
WITH (FORMAT csv, HEADER);

-- Export as JSON
COPY (SELECT json_agg(row_to_json(t)) FROM geodata.cities t) 
TO '/tmp/cities.json';

-- Export as GeoJSON
SELECT json_build_object(
    'type', 'FeatureCollection',
    'features', json_agg(json_build_object(
        'type', 'Feature',
        'properties', json_build_object('name', name, 'country', country),
        'geometry', ST_AsGeoJSON(location)::json
    ))
)
FROM geodata.cities;
```

### User and Permission Management
```sql
-- List users
SELECT usename, usesuper FROM pg_user;

-- Create new user
CREATE USER myuser WITH PASSWORD 'mypassword';

-- Grant permissions on database
GRANT CONNECT ON DATABASE geodata TO myuser;

-- Grant permissions on schema
GRANT USAGE ON SCHEMA geodata TO myuser;

-- Grant permissions on tables
GRANT SELECT ON ALL TABLES IN SCHEMA geodata TO myuser;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA geodata TO myuser;

-- Grant permissions on sequences
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA geodata TO myuser;

-- Revoke permissions
REVOKE SELECT ON geodata.cities FROM myuser;

-- Drop user
DROP USER myuser;
```

### Maintenance
```sql
-- Analyze database (updates statistics)
ANALYZE geodata.cities;

-- Vacuum database (cleans up dead rows)
VACUUM geodata.cities;

-- Full vacuum (rebuilds table)
VACUUM FULL geodata.cities;

-- Reindex database
REINDEX DATABASE geodata;

-- Check database integrity
SELECT * FROM pg_catalog.pg_constraint;
```

## Advanced Terminal Operations

### Backup and Restore

```bash
# Full database backup
pg_dump -h localhost -U postgres -d geodata > geodata_backup.sql

# Backup with compression
pg_dump -h localhost -U postgres -d geodata | gzip > geodata_backup.sql.gz

# Backup table only
pg_dump -h localhost -U postgres -d geodata -t geodata.cities > cities_backup.sql

# Backup schema structure only (no data)
pg_dump -h localhost -U postgres -d geodata --schema-only > geodata_schema.sql

# Restore from backup
psql -h localhost -U postgres -d geodata < geodata_backup.sql

# Restore with gzip
gunzip < geodata_backup.sql.gz | psql -h localhost -U postgres -d geodata

# Backup with Docker
docker compose exec postgres pg_dump -U postgres geodata > backup.sql

# Restore with Docker
docker compose exec -T postgres psql -U postgres geodata < backup.sql
```

### Monitoring

```bash
# Monitor active queries
watch 'psql -h localhost -U postgres -d geodata -c "SELECT datname, usename, query FROM pg_stat_activity WHERE datname = '"'"'geodata'"'"';"'

# Monitor long-running queries
psql -h localhost -U postgres -d geodata -c "SELECT pid, query, now() - pg_stat_activity.query_start AS duration FROM pg_stat_activity WHERE query != '<IDLE>' ORDER BY duration DESC;"

# Show all connections
psql -h localhost -U postgres -c "SELECT datname, count(*) FROM pg_stat_activity GROUP BY datname;"
```

### Using Psycopg2 from Terminal

```bash
# Create Python script
cat > query_db.py << 'EOF'
import psycopg2

conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="geodata",
    user="postgres",
    password="postgres"
)

cursor = conn.cursor()
cursor.execute("SELECT COUNT(*) FROM geodata.cities;")
print(f"Total cities: {cursor.fetchone()[0]}")
cursor.close()
conn.close()
EOF

# Run it
python query_db.py
```

## Tips and Tricks

1. **Set environment variables** to avoid typing credentials repeatedly:
   ```bash
   export PGHOST=localhost
   export PGPORT=5432
   export PGDATABASE=geodata
   export PGUSER=postgres
   export PGPASSWORD=postgres
   psql  # Now just use psql with no parameters
   ```

2. **Create `.pgpass` file** for password storage (more secure):
   ```bash
   cat > ~/.pgpass << EOF
   localhost:5432:geodata:postgres:postgres
   EOF
   chmod 600 ~/.pgpass
   ```

3. **Use aliases** for common commands:
   ```bash
   alias psql-local='psql -h localhost -U postgres -d geodata'
   ```

4. **Use watch command** for monitoring:
   ```bash
   watch -n 1 'psql -h localhost -U postgres -d geodata -c "SELECT COUNT(*) FROM geodata.cities;"'
   ```
