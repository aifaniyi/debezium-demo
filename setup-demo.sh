#!/bin/bash

echo "Setting up Debezium PostgreSQL to PostgreSQL replication demo..."

# Wait for services to be ready
echo "Waiting for services to start..."
sleep 30

# Create source table and insert sample data
echo "Creating source table and sample data..."
docker exec -it postgres-source psql -U postgres -d sourcedb -c "
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO customers (name, email) VALUES 
('John Doe', 'john@example.com'),
('Jane Smith', 'jane@example.com'),
('Bob Johnson', 'bob@example.com');
"

# Create target table
echo "Creating target table..."
docker exec -it postgres-target psql -U postgres -d targetdb -c "
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
"

# Configure Debezium source connector
echo "Configuring Debezium source connector..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
    "name": "postgres-source-connector",
    "config": {
      "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
      "database.hostname": "postgres-source",
      "database.port": "5432",
      "database.user": "postgres",
      "database.password": "postgres",
      "database.dbname": "sourcedb",
      "topic.prefix": "dbserver1",
      "table.include.list": "public.customers",
      "plugin.name": "pgoutput"
    }
  }'

# Wait for connector to be ready
sleep 10

# Configure JDBC sink connector for target database
echo "Configuring JDBC sink connector..."
curl -X POST http://localhost:8083/connectors \
  -H "Content-Type: application/json" \
  -d '{
    "name": "postgres-sink-connector",
    "config": {
      "connector.class": "io.debezium.connector.jdbc.JdbcSinkConnector",
      "connection.url": "jdbc:postgresql://postgres-target:5432/targetdb",
      "connection.username": "postgres",
      "connection.password": "postgres",
      "topics": "dbserver1.public.customers",
      "insert.mode": "upsert",
      "primary.key.mode": "record_key",
      "table.name.format": "customers"
    }
  }'

echo "Demo setup complete!"
echo "Source DB: localhost:5432 (sourcedb)"
echo "Target DB: localhost:5433 (targetdb)"
echo "Connect API: localhost:8083"

echo "Test the replication by inserting data into the source database:"
echo "docker exec -it postgres-source psql -U postgres -d sourcedb"
echo "INSERT INTO customers (name, email) VALUES ('Test User', 'test@example.com');"