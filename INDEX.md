# PostgreSQL + PostGIS Project Index

Complete local PostgreSQL database setup with PostGIS, sample data, and comprehensive examples for integration with GeoServer, MLFLOW, and other services.

## 📁 Project Structure

```
2602-Postgress/
├── README.md                       # Main documentation (START HERE)
├── QUICKSTART.md                   # 5-minute quick start guide
├── TERMINAL_COMMANDS.md            # Terminal command reference
├── setup.sh                        # Setup helper script
├── docker/
│   ├── docker compose.yml          # Docker Compose configuration
│   └── init-scripts/
│       ├── 01-init-postgis.sql    # PostGIS initialization
│       └── 02-sample-data.sql     # Sample geospatial data
├── scripts/
│   ├── 01-init-postgis.sql        # Schema and tables (duplicate)
│   ├── 02-sample-data.sql         # Sample data inserts (duplicate)
│   └── queries.sql                # Common SQL queries
├── data/
│   ├── generate_sample_data.py    # Python script for CSV generation
│   ├── cities.csv                 # Cities data (CSV format)
│   ├── poi.csv                    # Points of interest (CSV format)
│   └── cities.geojson             # Cities data (GeoJSON format)
└── notebooks/
    └── PostgreSQL_PostGIS_Guide.ipynb  # Interactive Jupyter notebook
```

## 🚀 Getting Started

### Fastest Way to Start (2 minutes)

1. **Start services**:
   ```bash
   cd docker/
   docker compose up -d
   ```

2. **Connect to database**:
   ```bash
   docker compose exec postgres psql -U postgres -d geodata
   ```

3. **Try a query**:
   ```sql
   SELECT name, country FROM geodata.cities LIMIT 5;
   ```

For more details, see [QUICKSTART.md](QUICKSTART.md).

## 📚 Documentation Guide

| Document | Purpose | Best For |
|----------|---------|----------|
| [README.md](README.md) | Complete reference guide | Full documentation, troubleshooting, all use cases |
| [QUICKSTART.md](QUICKSTART.md) | 5-minute setup guide | Getting started quickly |
| [TERMINAL_COMMANDS.md](TERMINAL_COMMANDS.md) | Command reference | Terminal usage, SQL queries, administration |
| [PostgreSQL_PostGIS_Guide.ipynb](notebooks/PostgreSQL_PostGIS_Guide.ipynb) | Interactive notebook | Python examples, data queries, integration |

## 🔧 Key Components

### Docker Setup
- **PostgreSQL 15** with **PostGIS 3.3**
- **pgAdmin 4** web interface (http://localhost:5050)
- Persistent data storage
- Health checks enabled
- Pre-configured initialization scripts

### Sample Data
- **10 Cities** with coordinates and populations
- **5 Geographic Regions** with polygon boundaries
- **5 Major Streets** with linestring routes
- **10 Points of Interest** (landmarks, museums, monuments)

All data is pre-loaded on first startup.

### Connection Details
```
Host:       localhost
Port:       5432
Database:   geodata
Username:   postgres
Password:   postgres
```

## 💻 Usage Examples

### Using Docker

```bash
# Start
cd docker/
docker compose up -d

# View status
docker compose ps

# View logs
docker compose logs postgres

# Connect via psql
docker compose exec postgres psql -U postgres -d geodata

# Stop
docker compose down
```

### Using Python

```python
import psycopg2
import pandas as pd

# Direct connection
conn = psycopg2.connect(
    host="localhost", port=5432,
    database="geodata", user="postgres", password="postgres"
)

# Via SQLAlchemy
from sqlalchemy import create_engine
engine = create_engine('postgresql://postgres:postgres@localhost:5432/geodata')
df = pd.read_sql('SELECT * FROM geodata.cities;', con=engine)
```

### Using Terminal (psql)

```bash
# Connect
PGPASSWORD=postgres psql -h localhost -U postgres -d geodata

# Query
SELECT * FROM geodata.cities LIMIT 5;
SELECT postgis_full_version();
```

## 📦 Integration Examples

### GeoServer
See README.md → "Connection from External Tools" → "GeoServer"

### MLFLOW
See README.md → "Connection from External Tools" → "MLFLOW"

### QGIS
See README.md → "Connection from External Tools" → "QGIS"

### DBeaver
See README.md → "Connection from External Tools" → "DBeaver"

### Node.js
See README.md → "Connection from External Tools" → "Node.js"

## 📊 Sample Queries

### Basic Queries
```sql
-- List all cities
SELECT * FROM geodata.cities;

-- Count by country
SELECT country, COUNT(*) FROM geodata.cities GROUP BY country;
```

### Geospatial Queries
```sql
-- Distance from Paris to other cities
SELECT name, ST_Distance(location, 
    ST_Point(2.3522, 48.8566, 4326)::geography) / 1000 as distance_km
FROM geodata.cities ORDER BY distance_km;

-- Cities within 2000km of New York
SELECT name FROM geodata.cities
WHERE ST_DWithin(location, 
    ST_Point(-74.0060, 40.7128, 4326)::geography, 2000000)
ORDER BY name;
```

See [TERMINAL_COMMANDS.md](TERMINAL_COMMANDS.md) for comprehensive query examples.

## 🔒 Backup and Restore

### Backup
```bash
# Full backup
pg_dump -h localhost -U postgres -d geodata > backup.sql

# Via Docker
docker compose exec postgres pg_dump -U postgres geodata > backup.sql
```

### Restore
```bash
# From backup
psql -h localhost -U postgres -d geodata < backup.sql

# Via Docker
docker compose exec -T postgres psql -U postgres geodata < backup.sql
```

See README.md → "Backup and Restore" for more options.

## 🛠️ Management

### Check Database Size
```bash
docker compose exec postgres psql -U postgres -d geodata \
  -c "SELECT pg_size_pretty(pg_database_size('geodata'));"
```

### Analyze Performance
```sql
EXPLAIN ANALYZE
SELECT name FROM geodata.cities 
WHERE ST_DWithin(location, ST_Point(0,0, 4326)::geography, 100000);
```

### Vacuum and Analyze
```sql
VACUUM ANALYZE;
```

## 🐛 Troubleshooting

### Connection Issues
1. Check Docker is running: `docker compose ps`
2. Check logs: `docker compose logs postgres`
3. Verify port 5432 is not blocked: `lsof -i :5432`

### PostGIS Issues
1. Verify installation: `SELECT postgis_version();`
2. Check tables exist: `\dt geodata.*`

For detailed troubleshooting, see README.md → "Troubleshooting" section.

## 📖 File Descriptions

### docker compose.yml
Complete Docker Compose configuration with:
- PostgreSQL 15 with PostGIS 3.3
- pgAdmin web interface
- Persistent volumes
- Health checks
- Network configuration

### SQL Initialization Scripts
1. **01-init-postgis.sql**: Creates schema and tables with geospatial columns
2. **02-sample-data.sql**: Populates tables with sample world data

### Python Scripts
- **generate_sample_data.py**: Generates CSV and GeoJSON format data

### Jupyter Notebook
Complete interactive guide with:
- Connection setup
- Table creation examples
- Data insertion with pandas
- Spatial queries
- Terminal command examples

## 🎯 Next Steps

1. **Quick Start**: Follow [QUICKSTART.md](QUICKSTART.md)
2. **Full Setup**: Follow [README.md](README.md)
3. **Learn Commands**: Reference [TERMINAL_COMMANDS.md](TERMINAL_COMMANDS.md)
4. **Interactive Learning**: Run [PostgreSQL_PostGIS_Guide.ipynb](notebooks/PostgreSQL_PostGIS_Guide.ipynb)
5. **Integration**: Connect from your applications (GeoServer, MLFLOW, etc.)

## 📞 Support

- **Documentation**: Start with [README.md](README.md)
- **Quick Help**: See [QUICKSTART.md](QUICKSTART.md)
- **Commands**: Reference [TERMINAL_COMMANDS.md](TERMINAL_COMMANDS.md)
- **Examples**: Run Jupyter notebook
- **Logs**: `docker compose logs postgres`

## 🔗 External Resources

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [PostGIS Documentation](https://postgis.net/documentation/)
- [Docker Documentation](https://docs.docker.com/)
- [pgAdmin Documentation](https://www.pgadmin.org/docs/)

---

**Version**: 1.0
**PostgreSQL**: 15
**PostGIS**: 3.3
**Docker Compose**: 3.8+
**Last Updated**: February 2026
