# PostgreSQL + PostGIS Local Database Setup Guide

Complete guide for setting up a local PostgreSQL database with PostGIS extension using Docker, including sample geospatial data and integration examples.

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Quick Start](#quick-start)
3. [Project Structure](#project-structure)
4. [Database Connection Details](#database-connection-details)
5. [Services Overview](#services-overview)
6. [Getting Started](#getting-started)
7. [Data Management](#data-management)
8. [Python Integration](#python-integration)
9. [Connection from External Tools](#connection-from-external-tools)
10. [Troubleshooting](#troubleshooting)
11. [Backup and Restore](#backup-and-restore)
12. [Additional Resources](#additional-resources)

## Prerequisites

Before you start, ensure you have installed:

- **Docker**: [Install Docker](https://docs.docker.com/get-docker/)
- **Docker Compose**: [Install Docker Compose](https://docs.docker.com/compose/install/)
- **Python** (3.8+) - Optional, for Python examples
- **Git** - For cloning or version control

Verify installation:
```bash
docker --version
docker compose --version
python --version  # Optional
```

## Quick Start

### 1. Start Services
```bash
cd docker/
docker compose up -d
```

### 2. Verify Services are Running
```bash
docker compose ps
```

You should see both `postgres_local_db` and `pgadmin_local` as running.

### 3. Access pgAdmin (Optional)
- URL: [http://localhost:5050](http://localhost:5050)
- Email: `admin@example.com`
- Password: `admin`

### 4. Run Jupyter Notebook Examples
```bash
cd notebooks/
jupyter notebook PostgreSQL_PostGIS_Guide.ipynb
```

### 5. Terminal Examples
```bash
# Connect using psql
PGPASSWORD=postgres psql -h localhost -U postgres -d geodata

# Or via Docker
cd docker/
docker compose exec postgres psql -U postgres -d geodata
```

## Project Structure

```
2602-Postgress/
├── docker/
│   ├── docker compose.yml          # Docker Compose configuration
│   └── init-scripts/               # SQL initialization scripts
│       ├── 01-init-postgis.sql    # PostGIS setup and schema creation
│       └── 02-sample-data.sql     # Sample geospatial data
├── scripts/
│   ├── 01-init-postgis.sql        # Schema and table definitions
│   ├── 02-sample-data.sql         # Sample data inserts
│   └── queries.sql                # Common queries
├── data/
│   ├── generate_sample_data.py    # Python script to generate CSV files
│   ├── cities.csv                 # Sample cities data
│   ├── poi.csv                    # Points of interest data
│   └── cities.geojson             # GeoJSON format data
├── notebooks/
│   └── PostgreSQL_PostGIS_Guide.ipynb  # Comprehensive Jupyter notebook
├── TERMINAL_COMMANDS.md            # Terminal commands reference
└── README.md                       # This file
```

## Database Connection Details

### Connection Parameters

| Parameter | Value | Notes |
|-----------|-------|-------|
| **Host** | localhost | Or IP address of your computer |
| **Port** | 5432 | PostgreSQL default port |
| **Database** | geodata | Main working database |
| **Username** | postgres | Default superuser |
| **Password** | postgres | Default password |
| **PostgreSQL Version** | 15 | Latest stable version |
| **PostGIS Version** | 3.3 | Geospatial extension |

### pgAdmin Interface

| Parameter | Value |
|-----------|-------|
| **Web URL** | http://localhost:5050 |
| **Email** | admin@example.com |
| **Password** | admin |

## Services Overview

### PostgreSQL Database

- **Image**: postgis/postgis:15-3.3
- **Port**: 5432
- **Volume**: `postgres_data` - Persistent data storage
- **Health Check**: Enabled

**Features**:
- PostGIS extension pre-installed
- Sample schema with geospatial tables
- Persistent data storage
- Logging enabled for debugging

### pgAdmin Web Interface

- **Image**: dpage/pgadmin4:latest
- **Port**: 5050
- **Volume**: `pgadmin_data` - Configuration storage

**Features**:
- Visual database management
- SQL query editor
- Connection management
- Backup/restore utilities

## Getting Started

### Step 1: Start the Services

```bash
cd docker/
docker compose up -d
```

Monitor startup:
```bash
docker compose logs -f postgres
```

Wait for the message: `database system is ready to accept connections`

### Step 2: Verify PostGIS Installation

```bash
# Via Docker container
docker compose exec postgres psql -U postgres -d geodata -c "SELECT postgis_full_version();"

# Via your local psql (if installed)
PGPASSWORD=postgres psql -h localhost -U postgres -d geodata -c "SELECT postgis_full_version();"
```

### Step 3: Explore the Sample Data

```sql
-- List all tables
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'geodata';

-- Query cities
SELECT * FROM geodata.cities LIMIT 5;

-- Query points of interest
SELECT name, category FROM geodata.points_of_interest LIMIT 5;
```

### Step 4: Connect from Python

```python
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
```

## Data Management

### Included Sample Data

1. **Cities Table** (`geodata.cities`)
   - Major world cities with coordinates
   - Contains: id, name, country, population, location (GEOGRAPHY point)
   - 10 sample cities pre-loaded

2. **Regions Table** (`geodata.regions`)
   - Geographic regions with polygon boundaries
   - Contains: id, name, country, area_sqkm, boundary (GEOGRAPHY polygon)
   - 5 sample regions pre-loaded

3. **Streets Table** (`geodata.streets`)
   - Roads and streets with linestring routes
   - Contains: id, name, street_type, length_km, route (GEOGRAPHY linestring)
   - 5 sample streets pre-loaded

4. **Points of Interest Table** (`geodata.points_of_interest`)
   - Famous landmarks and attractions
   - Contains: id, name, category, description, location (GEOGRAPHY point)
   - 10 sample POIs pre-loaded

### Create New Table

```sql
-- Create a new table with geospatial data
CREATE TABLE geodata.hotels (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    city VARCHAR(100),
    rating NUMERIC(3,1),
    location GEOGRAPHY(POINT, 4326),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create spatial index
CREATE INDEX idx_hotels_location ON geodata.hotels USING GIST (location);

-- Insert sample data
INSERT INTO geodata.hotels (name, city, rating, location) VALUES
    ('Grand Hotel', 'Paris', 4.8, ST_Point(2.3522, 48.8566, 4326)::geography),
    ('Thames Hotel', 'London', 4.5, ST_Point(-0.1278, 51.5074, 4326)::geography);
```

### Import from CSV

```sql
-- Create table
CREATE TABLE geodata.my_data (
    id INTEGER,
    name VARCHAR(100),
    latitude NUMERIC,
    longitude NUMERIC
);

-- Import CSV
COPY geodata.my_data (id, name, latitude, longitude) 
FROM '/tmp/mydata.csv' 
WITH (FORMAT csv, HEADER);
```

## Python Integration

### Installation

```bash
pip install psycopg2-binary pandas geopandas shapely sqlalchemy
```

### Using psycopg2

```python
import psycopg2

# Connect
conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="geodata",
    user="postgres",
    password="postgres"
)

# Execute query
cursor = conn.cursor()
cursor.execute("SELECT name, country FROM geodata.cities LIMIT 5;")
results = cursor.fetchall()

for row in results:
    print(f"{row[0]}, {row[1]}")

cursor.close()
conn.close()
```

### Using SQLAlchemy + Pandas

```python
import pandas as pd
from sqlalchemy import create_engine

# Create engine
engine = create_engine('postgresql://postgres:postgres@localhost:5432/geodata')

# Read data
df = pd.read_sql('SELECT * FROM geodata.cities;', con=engine)
print(df)

# Write data
df.to_sql('my_table', con=engine, schema='geodata', if_exists='replace', index=False)

# Close connection
engine.dispose()
```

### Geospatial Queries with Python

```python
import pandas as pd
from sqlalchemy import create_engine

engine = create_engine('postgresql://postgres:postgres@localhost:5432/geodata')

# Find cities within 1000km of Paris
query = """
SELECT 
    name,
    country,
    ST_Distance(location, ST_Point(2.3522, 48.8566, 4326)::geography) / 1000 as distance_km
FROM geodata.cities
WHERE ST_DWithin(location, ST_Point(2.3522, 48.8566, 4326)::geography, 1000000)
ORDER BY distance_km;
"""

df = pd.read_sql(query, con=engine)
print(df)
```

## Connection from External Tools

### DBeaver

1. **Open DBeaver**
2. **Database** → **New Database Connection**
3. **Select PostgreSQL** → **Next**
4. **Fill Connection Details**:
   - Server Host: `localhost`
   - Port: `5432`
   - Database: `geodata`
   - Username: `postgres`
   - Password: `postgres`
5. **Test Connection** → **Finish**

### QGIS

1. **Layer** → **Add Layer** → **Add PostGIS Layer**
2. **Create New Connection**:
   - Name: `Local GeoData`
   - Host: `localhost`
   - Port: `5432`
   - Database: `geodata`
   - Username: `postgres`
   - Password: `postgres`
3. **Save** → **Connect**
4. **Select tables** to visualize on map

### GeoServer

1. **Access GeoServer Admin Console**
2. **Data** → **Data Stores** → **New Data Store**
3. **Select PostgreSQL** data store type
4. **Configure**:
   - Store Name: `geodata-local`
   - Database: `geodata`
   - Host: `localhost`
   - Port: `5432`
   - User: `postgres`
   - Password: `postgres`
5. **Save** → **Create Feature Type** → **Publish**

### MLFLOW

Connection string for MLFLOW:
```bash
export MLFLOW_TRACKING_URI="postgresql://postgres:postgres@localhost:5432/geodata"
mlflow server --backend-store-uri $MLFLOW_TRACKING_URI
```

### Node.js

```javascript
const { Client } = require('pg');

const client = new Client({
  host: 'localhost',
  port: 5432,
  database: 'geodata',
  user: 'postgres',
  password: 'postgres'
});

client.connect();

client.query('SELECT * FROM geodata.cities LIMIT 5;', (err, res) => {
  if (err) {
    console.error(err);
  } else {
    console.log(res.rows);
  }
  client.end();
});
```

### Command Line (psql)

```bash
# With environment variables
export PGHOST=localhost
export PGPORT=5432
export PGDATABASE=geodata
export PGUSER=postgres
export PGPASSWORD=postgres
psql

# Or direct
PGPASSWORD=postgres psql -h localhost -U postgres -d geodata

# Via Docker
docker compose exec postgres psql -U postgres -d geodata
```

## Troubleshooting

### Connection Issues

**Error: "Connection refused"**
```bash
# Check if Docker containers are running
docker compose ps

# Start containers if not running
docker compose up -d

# Check logs
docker compose logs postgres
```

**Error: "password authentication failed"**
- Default username: `postgres`
- Default password: `postgres`
- Check credentials in `docker compose.yml`

### PostGIS Issues

**Error: "PostGIS extension not found"**
```bash
# The image postgis/postgis:15-3.3 includes PostGIS
# Verify installation
PGPASSWORD=postgres psql -h localhost -U postgres -d geodata -c "SELECT postgis_version();"
```

**Cannot create GEOGRAPHY column**
```bash
# Ensure PostGIS is installed
psql -h localhost -U postgres -d geodata
CREATE EXTENSION IF NOT EXISTS postgis;
SELECT postgis_full_version();
```

### Performance Issues

**Slow queries**
```sql
-- Check existing indexes
SELECT * FROM pg_indexes WHERE schemaname='geodata';

-- Analyze query performance
EXPLAIN ANALYZE
SELECT name FROM geodata.cities 
WHERE ST_DWithin(location, ST_Point(0,0, 4326)::geography, 100000);

-- Rebuild indexes if needed
REINDEX INDEX idx_cities_location;
```

### Database Size

```bash
# Check database size
docker compose exec postgres psql -U postgres -d geodata -c "SELECT pg_size_pretty(pg_database_size('geodata'));"

# Check table sizes
docker compose exec postgres psql -U postgres -d geodata -c "
SELECT 
    tablename,
    pg_size_pretty(pg_total_relation_size('geodata.'||tablename)) as size
FROM pg_tables
WHERE schemaname='geodata'
ORDER BY pg_total_relation_size('geodata.'||tablename) DESC;"
```

### Docker Issues

**Container won't start**
```bash
# Check logs
docker compose logs postgres

# Remove container and restart
docker compose down
docker compose up -d
```

**Port already in use**
```bash
# Check what's using port 5432
lsof -i :5432

# Or use different port in docker compose.yml
# Change "5432:5432" to "5433:5432"
```

## Backup and Restore

### Backup Database

```bash
# Backup entire database
pg_dump -h localhost -U postgres -d geodata > geodata_backup.sql

# Backup with compression
pg_dump -h localhost -U postgres -d geodata | gzip > geodata_backup.sql.gz

# Backup specific table
pg_dump -h localhost -U postgres -d geodata -t geodata.cities > cities_backup.sql

# Via Docker
docker compose exec postgres pg_dump -U postgres geodata > backup.sql
```

### Restore Database

```bash
# Restore from backup
psql -h localhost -U postgres -d geodata < geodata_backup.sql

# Restore from compressed backup
gunzip < geodata_backup.sql.gz | psql -h localhost -U postgres -d geodata

# Via Docker
docker compose exec -T postgres psql -U postgres geodata < backup.sql
```

### Export to CSV

```sql
-- Export cities to CSV
COPY (SELECT * FROM geodata.cities) 
TO '/tmp/cities.csv' 
WITH (FORMAT csv, HEADER);

-- From command line
psql -h localhost -U postgres -d geodata -c "
COPY geodata.cities TO STDOUT WITH CSV HEADER" > cities.csv
```

### Import from CSV

```sql
-- Create table first
CREATE TABLE geodata.imported_data (
    id INTEGER,
    name VARCHAR(100),
    latitude NUMERIC,
    longitude NUMERIC
);

-- Import
COPY geodata.imported_data (id, name, latitude, longitude)
FROM '/tmp/data.csv'
WITH (FORMAT csv, HEADER);
```

## Additional Resources

### Documentation
- [PostgreSQL Official Documentation](https://www.postgresql.org/docs/)
- [PostGIS Documentation](https://postgis.net/documentation/)
- [Docker Documentation](https://docs.docker.com/)
- [pgAdmin Documentation](https://www.pgadmin.org/docs/)

### Useful Tools
- **DBeaver** - Universal database tool
- **QGIS** - Desktop GIS application
- **pgAdmin** - Web-based PostgreSQL interface (included)
- **Postman** - API testing (for REST endpoints)
- **VS Code Extensions**: 
  - PostgreSQL Extension
  - SQLTools

### PostGIS Functions
- `ST_Point()` - Create point geometry
- `ST_Distance()` - Calculate distance between geometries
- `ST_Contains()` - Check if geometry contains another
- `ST_Intersects()` - Check if geometries intersect
- `ST_DWithin()` - Check if geometries are within distance
- `ST_Area()` - Calculate area of geometry
- `ST_Buffer()` - Create buffer around geometry
- `ST_Union()` - Union of geometries
- `ST_AsGeoJSON()` - Convert to GeoJSON format

### Sample Queries

See [TERMINAL_COMMANDS.md](TERMINAL_COMMANDS.md) for comprehensive query examples.

## Maintenance

### Regular Tasks

```bash
# Weekly: Analyze database
VACUUM ANALYZE;

# Monthly: Full vacuum
VACUUM FULL ANALYZE;

# As needed: Reindex
REINDEX DATABASE geodata;
```

### Monitor Database

```bash
# Check active queries
SELECT pid, usename, query FROM pg_stat_activity 
WHERE datname = 'geodata' AND query != '<IDLE>';

# Show query duration
SELECT pid, query, now() - query_start as duration 
FROM pg_stat_activity 
WHERE query != '<IDLE>';
```

## File Locations in Docker

When working inside the container:

```
/var/lib/postgresql/data       - PostgreSQL data directory
/docker-entrypoint-initdb.d    - Initialization scripts
/var/log/postgresql/           - Log files
```

## Next Steps

1. **Explore Sample Data**: Run queries in the Jupyter notebook
2. **Create Custom Tables**: Design tables for your use case
3. **Load Your Data**: Import CSV or other data sources
4. **Integrate with Applications**: Connect from your services
5. **Set Up Backups**: Implement regular backup routine
6. **Monitor Performance**: Use pgAdmin to monitor the database

## Support

For issues or questions:
- Check [TERMINAL_COMMANDS.md](TERMINAL_COMMANDS.md) for command reference
- Review [Troubleshooting](#troubleshooting) section
- Check Docker logs: `docker compose logs postgres`
- Visit [PostGIS Documentation](https://postgis.net/documentation/)

---

**Last Updated**: February 2026
**PostgreSQL Version**: 15
**PostGIS Version**: 3.3
