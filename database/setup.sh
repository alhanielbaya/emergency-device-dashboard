#!/bin/bash

# Emergency Device Dashboard - Database Setup Script
# This script creates the database and runs migrations on AWS RDS

# Exit on error
set -e

# Configuration - Set these environment variables before running
: ${DB_HOST:="your-rds-endpoint.region.rds.amazonaws.com"}
: ${DB_PORT:=5432}
: ${DB_NAME:="emergency_dashboard"}
: ${DB_USER:="postgres"}
: ${DB_PASSWORD:="your_password"}

echo "========================================="
echo "Emergency Device Dashboard - Database Setup"
echo "========================================="
echo ""
echo "Database Host: $DB_HOST"
echo "Database Port: $DB_PORT"
echo "Database Name: $DB_NAME"
echo "Database User: $DB_USER"
echo ""

# Check if psql is installed
if ! command -v psql &> /dev/null; then
    echo "Error: psql is not installed. Please install PostgreSQL client."
    exit 1
fi

# Export PGPASSWORD to avoid interactive password prompt
export PGPASSWORD="$DB_PASSWORD"

# Test connection
echo "Testing database connection..."
if ! psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d postgres -c "SELECT 1" > /dev/null 2>&1; then
    echo "Error: Could not connect to database. Please check your credentials and network settings."
    exit 1
fi

echo "Connection successful!"

# Create database if it doesn't exist
echo "Creating database '$DB_NAME' if it doesn't exist..."
psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d postgres -c "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME'" | grep -q 1 || \
    psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d postgres -c "CREATE DATABASE $DB_NAME"

# Run schema
echo "Running database schema..."
psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -f schema.sql

echo ""
echo "========================================="
echo "Database setup completed successfully!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Update your server environment variables:"
echo "   ConnectionStrings__DefaultConnection=Host=$DB_HOST;Port=$DB_PORT;Database=$DB_NAME;Username=$DB_USER;Password=$DB_PASSWORD"
echo ""
echo "2. Deploy your API to AWS"
echo ""
