# Cassandra URL Shortener Service

A URL shortening service built with Spring Boot and Apache Cassandra, designed to demonstrate Cassandra cluster operations and data modeling.

## Features

- 🔗 Create short URLs from long URLs
- 📊 Track click analytics
- ⏰ URL expiration support
- 👤 User-based URL management
- 🗄️ Cassandra cluster integration
- 🌐 Web interface for testing
- 🔄 RESTful API

## Architecture

- **3-node Cassandra cluster** for high availability and fault tolerance
- **Spring Boot application** with REST API
- **In-memory storage** (can be easily replaced with Cassandra)
- **Web interface** for easy testing

## Prerequisites

- Docker and Docker Compose
- Java 17 or higher
- Maven

## Quick Start

### 1. Start Cassandra Cluster

```bash
# Start the 3-node Cassandra cluster
docker-compose up -d

# Wait for all nodes to be ready (check logs)
docker-compose logs -f cassandra-1
```

### 2. Verify Cassandra Cluster

```bash
# Check cluster status
docker exec -it cassandra-1 nodetool status

# Connect to Cassandra and verify keyspace
docker exec -it cassandra-1 cqlsh -e "DESCRIBE KEYSPACES;"
docker exec -it cassandra-1 cqlsh -e "USE url_shortener; DESCRIBE TABLES;"
```

### 3. Run the Application

```bash
# Build and run the Spring Boot application
./mvnw spring-boot:run
```

### 4. Access the Application

- **Web Interface**: http://localhost:8080
- **Health Check**: http://localhost:8080/api/urls/health
- **API Documentation**: See API endpoints below

## API Endpoints

### Create Short URL
```bash
POST /api/urls/shorten
Content-Type: application/json

{
  "originalUrl": "https://www.example.com/very/long/url",
  "userId": "user123",
  "expirationDays": 30
}
```

### Redirect to Original URL
```bash
GET /api/urls/redirect/{shortCode}
```

### Get URL Information
```bash
GET /api/urls/{shortCode}
```

### Delete URL
```bash
DELETE /api/urls/{shortCode}
```

### Get All URLs
```bash
GET /api/urls/all
```

### Health Check
```bash
GET /api/urls/health
```

## Cassandra Schema

The application uses the following Cassandra schema:

```sql
-- Keyspace
CREATE KEYSPACE url_shortener 
WITH replication = {
    'class': 'SimpleStrategy',
    'replication_factor': 3
};

-- URL mappings table
CREATE TABLE url_mappings (
    short_code text PRIMARY KEY,
    original_url text,
    created_at timestamp,
    expires_at timestamp,
    user_id text,
    clicks counter
);

-- Users table
CREATE TABLE users (
    user_id text PRIMARY KEY,
    username text,
    email text,
    created_at timestamp
);

-- Click analytics table
CREATE TABLE click_analytics (
    short_code text,
    click_time timestamp,
    ip_address text,
    user_agent text,
    referrer text,
    PRIMARY KEY (short_code, click_time)
);
```

## Testing the Service

### Using the Web Interface

1. Open http://localhost:8080 in your browser
2. Enter a long URL, user ID, and optional expiration days
3. Click "Create Short URL"
4. Test the generated short URL by clicking on it
5. View all created URLs in the list below

### Using curl

```bash
# Create a short URL
curl -X POST http://localhost:8080/api/urls/shorten \
  -H "Content-Type: application/json" \
  -d '{
    "originalUrl": "https://www.google.com",
    "userId": "testuser",
    "expirationDays": 7
  }'

# Test redirect (replace {shortCode} with actual code)
curl -I http://localhost:8080/api/urls/redirect/{shortCode}

# Get URL info
curl http://localhost:8080/api/urls/{shortCode}

# Get all URLs
curl http://localhost:8080/api/urls/all
```

## Cassandra Cluster Management

### Check Cluster Status
```bash
# View cluster status
docker exec -it cassandra-1 nodetool status

# View cluster info
docker exec -it cassandra-1 nodetool info
```

### Monitor Cluster
```bash
# View cluster metrics
docker exec -it cassandra-1 nodetool cfstats

# Check compaction status
docker exec -it cassandra-1 nodetool compactionstats
```

### Backup and Restore
```bash
# Create snapshot
docker exec -it cassandra-1 nodetool snapshot url_shortener

# List snapshots
docker exec -it cassandra-1 nodetool listsnapshots
```

## Development

### Project Structure
```
src/
├── main/
│   ├── java/com/cassandra/cassandra_project/
│   │   ├── controller/     # REST controllers
│   │   ├── service/        # Business logic
│   │   ├── model/          # Data models
│   │   └── config/         # Configuration
│   └── resources/
│       ├── static/         # Web interface
│       └── application.yml # Application config
├── test/                   # Test files
cassandra-init/             # Cassandra initialization scripts
docker-compose.yml          # Docker setup
```

### Adding Cassandra Integration

The current implementation uses in-memory storage. To integrate with Cassandra:

1. Add Cassandra dependencies to `pom.xml`
2. Implement `CassandraConfig` class
3. Create repository interfaces extending `CassandraRepository`
4. Update service layer to use repositories

### Running Tests
```bash
./mvnw test
```

## Troubleshooting

### Cassandra Connection Issues
- Ensure all Cassandra nodes are running: `docker-compose ps`
- Check logs: `docker-compose logs cassandra-1`
- Verify network connectivity: `docker network ls`

### Application Issues
- Check application logs: `./mvnw spring-boot:run`
- Verify Cassandra is accessible on ports 9042, 9043, 9044
- Check application.yml configuration

### Performance Issues
- Monitor Cassandra metrics: `docker exec -it cassandra-1 nodetool cfstats`
- Check JVM heap usage
- Review query patterns and indexes

## Cleanup

```bash
# Stop and remove containers
docker-compose down

# Remove volumes (this will delete all data)
docker-compose down -v

# Remove images
docker-compose down --rmi all
```

## Next Steps

- [ ] Implement full Cassandra integration
- [ ] Add authentication and authorization
- [ ] Implement rate limiting
- [ ] Add comprehensive test coverage
- [ ] Set up monitoring and alerting
- [ ] Implement data backup and recovery
- [ ] Add API documentation with Swagger
- [ ] Implement caching layer

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## License

This project is licensed under the MIT License. 