#!/bin/bash
# setup.sh - Helper script for PostgreSQL + PostGIS setup

set -e

echo "=========================================="
echo "PostgreSQL + PostGIS Setup Helper"
echo "=========================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Docker installation
check_docker() {
    echo -e "${BLUE}Checking Docker installation...${NC}"
    if ! command -v docker &> /dev/null; then
        echo -e "${YELLOW}Docker is not installed. Please install Docker first.${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ Docker is installed${NC}"
}

# Check Docker Compose installation
check_docker_compose() {
    echo -e "${BLUE}Checking Docker Compose installation...${NC}"
    if ! command -v docker compose &> /dev/null; then
        echo -e "${YELLOW}Docker Compose is not installed. Please install Docker Compose first.${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ Docker Compose is installed${NC}"
}

# Start services
start_services() {
    echo -e "${BLUE}Starting PostgreSQL and pgAdmin services...${NC}"
    cd docker/
    docker compose up -d
    cd ..
    echo -e "${GREEN}✓ Services started${NC}"
}

# Stop services
stop_services() {
    echo -e "${BLUE}Stopping services...${NC}"
    cd docker/
    docker compose down
    cd ..
    echo -e "${GREEN}✓ Services stopped${NC}"
}

# Check services status
check_status() {
    echo -e "${BLUE}Checking services status...${NC}"
    cd docker/
    docker compose ps
    cd ..
}

# Wait for database to be ready
wait_for_db() {
    echo -e "${BLUE}Waiting for database to be ready...${NC}"
    for i in {1..30}; do
        if docker compose -f docker/docker compose.yml exec -T postgres pg_isready -U postgres &> /dev/null; then
            echo -e "${GREEN}✓ Database is ready${NC}"
            return 0
        fi
        echo "Waiting... ($i/30)"
        sleep 1
    done
    echo -e "${YELLOW}⚠ Database took longer than expected to start${NC}"
}

# Verify PostGIS
verify_postgis() {
    echo -e "${BLUE}Verifying PostGIS installation...${NC}"
    docker compose -f docker/docker compose.yml exec -T postgres \
        psql -U postgres -d geodata -c "SELECT postgis_version();" || true
    echo -e "${GREEN}✓ PostGIS verification complete${NC}"
}

# Backup database
backup_database() {
    echo -e "${BLUE}Creating database backup...${NC}"
    timestamp=$(date +"%Y%m%d_%H%M%S")
    backup_file="geodata_backup_${timestamp}.sql"
    
    docker compose -f docker/docker compose.yml exec -T postgres \
        pg_dump -U postgres geodata > "$backup_file"
    
    echo -e "${GREEN}✓ Backup created: $backup_file${NC}"
}

# View logs
view_logs() {
    echo -e "${BLUE}Displaying PostgreSQL logs...${NC}"
    cd docker/
    docker compose logs postgres
    cd ..
}

# Connect to database
connect_db() {
    echo -e "${BLUE}Connecting to PostgreSQL...${NC}"
    docker compose -f docker/docker compose.yml exec postgres \
        psql -U postgres -d geodata
}

# Generate sample data
generate_sample_data() {
    echo -e "${BLUE}Generating sample data files...${NC}"
    if command -v python3 &> /dev/null; then
        python3 data/generate_sample_data.py
        echo -e "${GREEN}✓ Sample data generated${NC}"
    else
        echo -e "${YELLOW}Python 3 is not installed. Skipping sample data generation.${NC}"
    fi
}

# Show help
show_help() {
    cat << EOF
PostgreSQL + PostGIS Setup Helper

Usage: ./setup.sh [COMMAND]

Commands:
    start       - Start PostgreSQL and pgAdmin services
    stop        - Stop services
    status      - Check services status
    wait        - Wait for database to be ready
    verify      - Verify PostGIS installation
    logs        - View PostgreSQL logs
    connect     - Connect to PostgreSQL database
    backup      - Create database backup
    generate    - Generate sample data files
    help        - Show this help message

Examples:
    ./setup.sh start
    ./setup.sh status
    ./setup.sh connect
    ./setup.sh backup

For detailed instructions, see README.md
EOF
}

# Main script logic
case "${1:-help}" in
    start)
        check_docker
        check_docker_compose
        start_services
        wait_for_db
        verify_postgis
        echo ""
        echo -e "${GREEN}=========================================="
        echo "Setup Complete!"
        echo "=========================================="
        echo -e "PostgreSQL: localhost:5432${NC}"
        echo -e "pgAdmin: http://localhost:5050${NC}"
        echo ""
        ;;
    stop)
        stop_services
        ;;
    status)
        check_status
        ;;
    wait)
        wait_for_db
        ;;
    verify)
        verify_postgis
        ;;
    logs)
        view_logs
        ;;
    connect)
        connect_db
        ;;
    backup)
        backup_database
        ;;
    generate)
        generate_sample_data
        ;;
    help)
        show_help
        ;;
    *)
        echo "Unknown command: $1"
        show_help
        exit 1
        ;;
esac
