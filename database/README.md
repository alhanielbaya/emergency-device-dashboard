# Database Setup for AWS RDS

This folder contains the database schema and setup scripts for the Emergency Device Dashboard PostgreSQL database on AWS RDS.

## Files

- `schema.sql` - PostgreSQL database schema with all tables and indexes
- `setup.sh` - Linux/Mac setup script
- `setup.bat` - Windows setup script

## Prerequisites

1. AWS RDS PostgreSQL instance running
2. PostgreSQL client installed (`psql` command available)
3. Security group configured to allow connections from your API server

## Setup Instructions

### Option 1: Using the Setup Script

1. Edit `setup.bat` (Windows) or `setup.sh` (Linux/Mac) and update the database credentials:
   - `DB_HOST` - Your RDS endpoint (e.g., `my-db.xxxx.us-east-1.rds.amazonaws.com`)
   - `DB_PORT` - PostgreSQL port (default: 5432)
   - `DB_NAME` - Database name (e.g., `emergency_dashboard`)
   - `DB_USER` - Database username
   - `DB_PASSWORD` - Database password

2. Run the script:
   - Windows: Double-click `setup.bat` or run from command prompt
   - Linux/Mac: Run `chmod +x setup.sh` then `./setup.sh`

### Option 2: Manual Setup

1. Connect to your RDS instance using psql or a GUI tool like pgAdmin:
   ```bash
   psql -h your-rds-endpoint.region.rds.amazonaws.com -U postgres -d postgres
   ```

2. Create the database:
   ```sql
   CREATE DATABASE emergency_dashboard;
   ```

3. Run the schema:
   ```bash
   psql -h your-rds-endpoint.region.rds.amazonaws.com -U postgres -d emergency_dashboard -f schema.sql
   ```

## Required Environment Variables

After setting up the database, configure these environment variables for your API:

```bash
# Connection string
ConnectionStrings__DefaultConnection=Host=your-rds-endpoint;Port=5432;Database=emergency_dashboard;Username=postgres;Password=your_password
```

## Security Notes

- The `schema.sql` file is safe to commit to version control as it contains no sensitive data
- The setup scripts contain placeholders for credentials - update them before running
- Consider using AWS Secrets Manager for storing database credentials in production
- Ensure your RDS security group only allows access from your API server's IP range
