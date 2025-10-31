# Debezium PostgreSQL to PostgreSQL Replication Demo

This demo sets up real-time replication between two PostgreSQL databases using Debezium.

## Architecture

- **Source PostgreSQL**: Port 5432 (sourcedb)
- **Target PostgreSQL**: Port 5433 (targetdb)  
- **Kafka**: Port 9092
- **Debezium Connect**: Port 8083

## Quick Start

1. Start all services:
```bash
docker-compose up -d
```

2. Run the setup script:
```bash
./setup-demo.sh
```

3. Test replication by inserting data into source:
```bash
docker exec -it postgres-source psql -U postgres -d sourcedb
INSERT INTO customers (name, email) VALUES ('New Customer', 'new@example.com');
```

4. Verify data in target:
```bash
docker exec -it postgres-target psql -U postgres -d targetdb
SELECT * FROM customers;
```

## Monitoring

- Check connector status: `curl http://localhost:8083/connectors`
- View Kafka topics: `docker exec kafka kafka-topics --bootstrap-server localhost:9092 --list`
- Monitor Kafka cluster via Kafbat UI at `http://localhost:8080` (if Kafbat is deployed)

## Cleanup

```bash
docker-compose down -v
```