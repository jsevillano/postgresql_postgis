
# Quick Start Guide - PostgreSQL + PostGIS Local Database

Get up and running in 5 minutes!

## 1. Start the Database

```bash
cd docker/
docker compose up -d
```

**Expected output**:
```
Creating network "postgres_network" with driver "bridge"
Creating postgres_local_db ... done
Creating pgadmin_local ... done
```

## 2. Verify It's Running

```bash
docker compose ps
```

You should see both containers as "Up".

## 3. Access Your Database

### Via Terminal (psql)
```bash
# Direct connection (requires postgresql client: sudo apt install postgresql-client-common)
PGPASSWORD=postgres psql -h localhost -U postgres -d geodata 

# Or via Docker
docker compose exec postgres psql -U postgres -d geodata
```

### Via pgAdmin Web Interface
- Open: http://localhost:5050
- Email: `admin@example.com`
- Password: `admin`

- Server configuration:
    - server name: postgis
    - host: postgres_local_db
    - port: 5432
    - database: geodata
    - user: postgres
    - password: postgres


## 4. Try Sample Queries

Once connected via psql:

```sql
-- See all tables
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'geodata';

-- Query sample cities
SELECT name, country, population FROM geodata.cities LIMIT 5;

-- Check PostGIS version
SELECT postgis_full_version();

-- Geospatial query: Find cities within 1000km of Paris
SELECT 
    name,
    ST_Distance(location, ST_Point(2.3522, 48.8566, 4326)::geography) / 1000 as distance_km
FROM geodata.cities
WHERE ST_DWithin(location, ST_Point(2.3522, 48.8566, 4326)::geography, 1000000)
ORDER BY distance_km;
```

## 5. Use Python

```python
import psycopg2
import pandas as pd

# Connect
conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="geodata",
    user="postgres",
    password="postgres"
)

# Or with pandas + SQLAlchemy
from sqlalchemy import create_engine
engine = create_engine('postgresql://postgres:postgres@localhost:5432/geodata')
df = pd.read_sql('SELECT * FROM geodata.cities;', con=engine)
print(df)
```

## 6. Jupyter Notebook Examples

```bash
cd notebooks/
jupyter notebook PostgreSQL_PostGIS_Guide.ipynb
```

## 7. View Logs (If Issues Occur)

```bash
cd docker/
docker compose logs postgres
```

## 8. Stop Services

```bash
cd docker/
docker compose down
```

## 🎯 Key Connection Details

| Item | Value |
|------|-------|
| Host | localhost |
| Port | 5432 |
| Database | geodata |
| User | postgres |
| Password | postgres |
| pgAdmin | http://localhost:5050 |

## 📚 Sample Tables Available

- **geodata.cities** - 10 major world cities with coordinates
- **geodata.regions** - Geographic regions with polygon boundaries
- **geodata.streets** - Main streets with linestring routes
- **geodata.points_of_interest** - Famous landmarks and attractions

## ⚙️ Common Commands

```bash
# Start services
cd docker/ && docker compose up -d

# Check status
docker compose ps

# View logs
docker compose logs postgres

# Stop services
docker compose down

# Backup database
docker compose exec postgres pg_dump -U postgres geodata > backup.sql

# Create new database user
docker compose exec postgres psql -U postgres -c "CREATE USER myuser WITH PASSWORD 'mypass';"
```

## 🔗 Connect from External Tools

### DBeaver
1. New Connection → PostgreSQL
2. Host: localhost, Port: 5432
3. Database: geodata, User: postgres, Password: postgres

### QGIS
1. Layer → Add PostGIS Layer
2. Create new connection with above details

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
```

## 🆘 Troubleshooting

**"Connection refused"**
- Ensure Docker is running: `docker compose ps`
- Check logs: `docker compose logs postgres`

**"Port 5432 already in use"**
- Stop the conflicting service or change port in `docker compose.yml`

**"Can't find Docker Compose"**
- Install Docker Compose: https://docs.docker.com/compose/install/

## 📖 Full Documentation

See [README.md](README.md) for comprehensive documentation.

---

🎉 You're ready to start using PostgreSQL + PostGIS!
