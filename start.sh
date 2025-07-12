#!/bin/bash

echo "🚀 Starting Cassandra URL Shortener Service"
echo "==========================================="

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
echo -e "\n${YELLOW}Checking prerequisites...${NC}"

if ! command_exists docker; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

if ! command_exists docker-compose; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

if ! command_exists java; then
    echo "❌ Java is not installed. Please install Java 17 or higher."
    exit 1
fi

echo -e "${GREEN}✅ All prerequisites are met${NC}"

# Start Cassandra cluster
echo -e "\n${YELLOW}Starting Cassandra cluster...${NC}"
docker-compose up -d

if [ $? -ne 0 ]; then
    echo "❌ Failed to start Cassandra cluster"
    exit 1
fi

echo -e "${GREEN}✅ Cassandra cluster started${NC}"

# Wait for Cassandra to be ready
echo -e "\n${YELLOW}Waiting for Cassandra to be ready...${NC}"
for i in {1..60}; do
    if docker exec cassandra-1 cqlsh -e "SELECT release_version FROM system.local;" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Cassandra is ready${NC}"
        break
    fi
    if [ $i -eq 60 ]; then
        echo "❌ Cassandra failed to start within timeout"
        exit 1
    fi
    echo -n "."
    sleep 2
done

# Check cluster status
echo -e "\n${YELLOW}Checking cluster status...${NC}"
docker exec cassandra-1 nodetool status

# Start Spring Boot application
echo -e "\n${YELLOW}Starting Spring Boot application...${NC}"
echo "The application will be available at: http://localhost:8080"
echo "Press Ctrl+C to stop the application"

# Run the Spring Boot application
./mvnw spring-boot:run 