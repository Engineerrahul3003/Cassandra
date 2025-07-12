#!/bin/bash

echo "🔍 Testing Cassandra URL Shortener Service"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✅ $2${NC}"
    else
        echo -e "${RED}❌ $2${NC}"
    fi
}

# Check if Docker is running
echo -e "\n${YELLOW}1. Checking Docker...${NC}"
if docker info > /dev/null 2>&1; then
    print_status 0 "Docker is running"
else
    print_status 1 "Docker is not running"
    exit 1
fi

# Check if docker-compose is available
echo -e "\n${YELLOW}2. Checking Docker Compose...${NC}"
if docker-compose --version > /dev/null 2>&1; then
    print_status 0 "Docker Compose is available"
else
    print_status 1 "Docker Compose is not available"
    exit 1
fi

# Start Cassandra cluster
echo -e "\n${YELLOW}3. Starting Cassandra cluster...${NC}"
docker-compose up -d
sleep 30  # Wait for Cassandra to start

# Check if containers are running
echo -e "\n${YELLOW}4. Checking container status...${NC}"
if docker-compose ps | grep -q "Up"; then
    print_status 0 "Cassandra containers are running"
else
    print_status 1 "Cassandra containers failed to start"
    docker-compose logs
    exit 1
fi

# Wait for Cassandra to be ready
echo -e "\n${YELLOW}5. Waiting for Cassandra to be ready...${NC}"
for i in {1..60}; do
    if docker exec cassandra-1 cqlsh -e "SELECT release_version FROM system.local;" > /dev/null 2>&1; then
        print_status 0 "Cassandra is ready"
        break
    fi
    if [ $i -eq 60 ]; then
        print_status 1 "Cassandra failed to start within timeout"
        exit 1
    fi
    echo -n "."
    sleep 2
done

# Check cluster status
echo -e "\n${YELLOW}6. Checking cluster status...${NC}"
if docker exec cassandra-1 nodetool status | grep -q "UN"; then
    print_status 0 "Cluster nodes are up and running"
else
    print_status 1 "Cluster nodes are not ready"
    docker exec cassandra-1 nodetool status
fi

# Check keyspace
echo -e "\n${YELLOW}7. Checking keyspace...${NC}"
if docker exec cassandra-1 cqlsh -e "DESCRIBE KEYSPACES;" | grep -q "url_shortener"; then
    print_status 0 "Keyspace 'url_shortener' exists"
else
    print_status 1 "Keyspace 'url_shortener' not found"
fi

# Check tables
echo -e "\n${YELLOW}8. Checking tables...${NC}"
if docker exec cassandra-1 cqlsh -e "USE url_shortener; DESCRIBE TABLES;" | grep -q "url_mappings"; then
    print_status 0 "Table 'url_mappings' exists"
else
    print_status 1 "Table 'url_mappings' not found"
fi

# Test data insertion
echo -e "\n${YELLOW}9. Testing data insertion...${NC}"
docker exec cassandra-1 cqlsh -e "USE url_shortener; INSERT INTO url_mappings (short_code, original_url, created_at, user_id) VALUES ('test123', 'https://www.example.com', toTimestamp(now()), 'testuser');"
if [ $? -eq 0 ]; then
    print_status 0 "Data insertion successful"
else
    print_status 1 "Data insertion failed"
fi

# Test data retrieval
echo -e "\n${YELLOW}10. Testing data retrieval...${NC}"
if docker exec cassandra-1 cqlsh -e "USE url_shortener; SELECT * FROM url_mappings WHERE short_code = 'test123';" | grep -q "test123"; then
    print_status 0 "Data retrieval successful"
else
    print_status 1 "Data retrieval failed"
fi

# Check if Spring Boot app is running (if port 8080 is available)
echo -e "\n${YELLOW}11. Checking Spring Boot application...${NC}"
if curl -s http://localhost:8080/api/urls/health > /dev/null 2>&1; then
    print_status 0 "Spring Boot application is running"
else
    print_status 1 "Spring Boot application is not running (start with: ./mvnw spring-boot:run)"
fi

# Test API endpoints (if app is running)
if curl -s http://localhost:8080/api/urls/health > /dev/null 2>&1; then
    echo -e "\n${YELLOW}12. Testing API endpoints...${NC}"
    
    # Test health endpoint
    if curl -s http://localhost:8080/api/urls/health | grep -q "running"; then
        print_status 0 "Health endpoint working"
    else
        print_status 1 "Health endpoint failed"
    fi
    
    # Test URL creation
    RESPONSE=$(curl -s -X POST http://localhost:8080/api/urls/shorten \
        -H "Content-Type: application/json" \
        -d '{"originalUrl": "https://www.google.com", "userId": "testuser"}')
    
    if echo "$RESPONSE" | grep -q "shortCode"; then
        print_status 0 "URL creation endpoint working"
        SHORT_CODE=$(echo "$RESPONSE" | grep -o '"shortCode":"[^"]*"' | cut -d'"' -f4)
        echo "   Created short code: $SHORT_CODE"
    else
        print_status 1 "URL creation endpoint failed"
    fi
fi

echo -e "\n${GREEN}🎉 Testing completed!${NC}"
echo -e "\n${YELLOW}Next steps:${NC}"
echo "1. Open http://localhost:8080 in your browser"
echo "2. Test the URL shortener interface"
echo "3. Use the API endpoints to create and manage URLs"
echo "4. Monitor Cassandra cluster with: docker exec -it cassandra-1 nodetool status"

echo -e "\n${YELLOW}Useful commands:${NC}"
echo "- View Cassandra logs: docker-compose logs -f cassandra-1"
echo "- Check cluster status: docker exec -it cassandra-1 nodetool status"
echo "- Connect to Cassandra: docker exec -it cassandra-1 cqlsh"
echo "- Stop cluster: docker-compose down" 