-- Emergency Device Dashboard Database Schema
-- This file contains the PostgreSQL schema for AWS RDS

-- Create Users table
CREATE TABLE IF NOT EXISTS "Users" (
    "Id" VARCHAR(255) PRIMARY KEY,
    "Name" VARCHAR(255) NOT NULL,
    "Email" VARCHAR(255) UNIQUE NOT NULL,
    "PasswordHash" VARCHAR(255) NOT NULL,
    "Phone" VARCHAR(50) NOT NULL,
    "Address" VARCHAR(500) NOT NULL,
    "DateOfBirth" TIMESTAMP NOT NULL,
    "LockboxCode" VARCHAR(50) NOT NULL,
    "EmergencyContacts" JSONB NOT NULL DEFAULT '[]',
    "MedicalConditions" JSONB NOT NULL DEFAULT '[]',
    "Medications" JSONB NOT NULL DEFAULT '[]',
    "Notes" TEXT NOT NULL DEFAULT '',
    "CreatedAt" TIMESTAMP NOT NULL DEFAULT NOW(),
    "UpdatedAt" TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Create Admins table
CREATE TABLE IF NOT EXISTS "Admins" (
    "Id" VARCHAR(255) PRIMARY KEY,
    "Name" VARCHAR(255) NOT NULL,
    "Email" VARCHAR(255) UNIQUE NOT NULL,
    "PasswordHash" VARCHAR(255) NOT NULL,
    "CreatedAt" TIMESTAMP NOT NULL DEFAULT NOW(),
    "UpdatedAt" TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Create Devices table
CREATE TABLE IF NOT EXISTS "Devices" (
    "Id" VARCHAR(255) PRIMARY KEY,
    "UserId" VARCHAR(255) NOT NULL REFERENCES "Users"("Id") ON DELETE CASCADE,
    "Type" INTEGER NOT NULL,
    "Status" INTEGER NOT NULL,
    "BatteryLevel" INTEGER NOT NULL,
    "LastHeartbeat" TIMESTAMP NOT NULL,
    "SignalStrength" INTEGER NOT NULL,
    "CreatedAt" TIMESTAMP NOT NULL DEFAULT NOW(),
    "UpdatedAt" TIMESTAMP NOT NULL DEFAULT NOW()
);

-- Create Alerts table
CREATE TABLE IF NOT EXISTS "Alerts" (
    "Id" VARCHAR(255) PRIMARY KEY,
    "DeviceId" VARCHAR(255) NOT NULL REFERENCES "Devices"("Id") ON DELETE CASCADE,
    "UserId" VARCHAR(255) NOT NULL REFERENCES "Users"("Id") ON DELETE CASCADE,
    "Type" INTEGER NOT NULL,
    "Severity" INTEGER NOT NULL,
    "Message" TEXT NOT NULL,
    "Timestamp" TIMESTAMP NOT NULL,
    "Acknowledged" BOOLEAN NOT NULL DEFAULT FALSE,
    "AcknowledgedBy" VARCHAR(255),
    "AcknowledgedAt" TIMESTAMP
);

-- Create LogEntries table
CREATE TABLE IF NOT EXISTS "LogEntries" (
    "Id" VARCHAR(255) PRIMARY KEY,
    "Timestamp" TIMESTAMP NOT NULL,
    "Level" INTEGER NOT NULL,
    "Category" INTEGER NOT NULL,
    "Message" TEXT NOT NULL,
    "UserId" VARCHAR(255) REFERENCES "Users"("Id") ON DELETE SET NULL,
    "DeviceId" VARCHAR(255) REFERENCES "Devices"("Id") ON DELETE SET NULL,
    "Details" TEXT
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS "IX_Users_Email" ON "Users"("Email");
CREATE INDEX IF NOT EXISTS "IX_Admins_Email" ON "Admins"("Email");
CREATE INDEX IF NOT EXISTS "IX_Devices_UserId" ON "Devices"("UserId");
CREATE INDEX IF NOT EXISTS "IX_Alerts_DeviceId" ON "Alerts"("DeviceId");
CREATE INDEX IF NOT EXISTS "IX_Alerts_UserId" ON "Alerts"("UserId");
CREATE INDEX IF NOT EXISTS "IX_LogEntries_Timestamp" ON "LogEntries"("Timestamp");
CREATE INDEX IF NOT EXISTS "IX_LogEntries_UserId" ON "LogEntries"("UserId");
CREATE INDEX IF NOT EXISTS "IX_LogEntries_DeviceId" ON "LogEntries"("DeviceId");
