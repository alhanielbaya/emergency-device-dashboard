@echo off
REM Emergency Device Dashboard - Database Setup Script (Windows)
REM This script creates the database and runs migrations on AWS RDS

REM Set your database credentials
set DB_HOST=your-rds-endpoint.region.rds.amazonaws.com
set DB_PORT=5432
set DB_NAME=emergency_dashboard
set DB_USER=postgres
set DB_PASSWORD=your_password

echo =========================================
echo Emergency Device Dashboard - Database Setup
echo =========================================
echo.
echo Database Host: %DB_HOST%
echo Database Port: %DB_PORT%
echo Database Name: %DB_NAME%
echo Database User: %DB_USER%
echo.

REM Check if psql is installed
where psql >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Error: psql is not installed. Please install PostgreSQL client.
    exit /b 1
)

REM Export PGPASSWORD to avoid interactive password prompt
set PGPASSWORD=%DB_PASSWORD%

REM Test connection
echo Testing database connection...
psql -h "%DB_HOST%" -p %DB_PORT% -U %DB_USER% -d postgres -c "SELECT 1" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Error: Could not connect to database. Please check your credentials and network settings.
    exit /b 1
)

echo Connection successful!

REM Create database if it doesn't exist
echo Creating database '%DB_NAME%' if it doesn't exist...
psql -h "%DB_HOST%" -p %DB_PORT% -U %DB_USER% -d postgres -c "SELECT 1 FROM pg_database WHERE datname = '%DB_NAME%'" | findstr /C:"1" >nul
if %ERRORLEVEL% NEQ 0 (
    psql -h "%DB_HOST%" -p %DB_PORT% -U %DB_USER% -d postgres -c "CREATE DATABASE %DB_NAME%"
)

REM Run schema
echo Running database schema...
psql -h "%DB_HOST%" -p %DB_PORT% -U %DB_USER% -d %DB_NAME% -f schema.sql

echo.
echo =========================================
echo Database setup completed successfully!
echo =========================================
echo.
echo Next steps:
echo 1. Update your server environment variables:
echo    ConnectionStrings__DefaultConnection=Host=%DB_HOST%;Port=%DB_PORT%;Database=%DB_NAME%;Username=%DB_USER%;Password=%DB_PASSWORD%
echo.
echo 2. Deploy your API to AWS
echo.

pause
