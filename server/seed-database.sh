#!/bin/bash

# Database Seeding Script for Emergency Device Dashboard
# This script populates the API with mock data

API_URL="http://localhost:8080"
echo "🌱 Seeding database with mock data..."
echo ""

# Function to register a user
register_user() {
    local name=$1
    local email=$2
    local phone=$3
    local address=$4
    local dob=$5
    local lockbox=$6
    
    curl -s -X POST "${API_URL}/api/auth/register" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"${name}\",
            \"email\": \"${email}\",
            \"password\": \"password123\",
            \"phone\": \"${phone}\",
            \"address\": \"${address}\",
            \"dateOfBirth\": \"${dob}T00:00:00Z\",
            \"lockboxCode\": \"${lockbox}\",
            \"emergencyContacts\": [],
            \"medicalConditions\": [],
            \"medications\": [],
            \"notes\": \"\"
        }" | jq -r '.user.id // empty'
}

# Function to create a device
create_device() {
    local userId=$1
    local type=$2
    
    curl -s -X POST "${API_URL}/api/devices" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer ${ADMIN_TOKEN}" \
        -d "{
            \"userId\": \"${userId}\",
            \"type\": \"${type}\"
        }" | jq -r '.id // empty'
}

# Function to update device status
update_device() {
    local deviceId=$1
    local status=$2
    local battery=$3
    local signal=$4
    
    curl -s -X PUT "${API_URL}/api/devices/${deviceId}" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer ${ADMIN_TOKEN}" \
        -d "{
            \"status\": \"${status}\",
            \"batteryLevel\": ${battery},
            \"signalStrength\": \"${signal}\"
        }" > /dev/null
}

# First, login as admin to get a token
echo "🔑 Getting admin token..."
ADMIN_TOKEN=$(curl -s -X POST "${API_URL}/api/auth/login" \
    -H "Content-Type: application/json" \
    -d '{
        "email": "1@example.com",
        "password": "123"
    }' | jq -r '.token // empty')

if [ -z "$ADMIN_TOKEN" ]; then
    echo "❌ Failed to login. Make sure the user 1@example.com exists."
    echo "   Run: curl -X POST http://localhost:8080/api/auth/register -H 'Content-Type: application/json' -d '{\"name\":\"Admin\",\"email\":\"1@example.com\",\"password\":\"123\",\"phone\":\"123\",\"address\":\"123\",\"dateOfBirth\":\"2000-01-01T00:00:00Z\",\"lockboxCode\":\"123\",\"emergencyContacts\":[],\"medicalConditions\":[],\"medications\":[],\"notes\":\"\"}'"
    exit 1
fi

echo "✅ Got admin token"
echo ""

# Register users
echo "👥 Creating users..."
USER1=$(register_user "Margaret Johnson" "margaret.j@email.com" "(555) 123-4567" "123 Oak Street, Springfield, IL 62701" "1945-03-15" "KLB-4521")
USER2=$(register_user "Harold Thompson" "h.thompson@email.com" "(555) 234-5678" "456 Maple Avenue, Springfield, IL 62702" "1950-07-22" "KLB-7834")
USER3=$(register_user "Dorothy Martinez" "d.martinez@email.com" "(555) 345-6789" "789 Pine Road, Springfield, IL 62703" "1938-11-08" "KLB-2198")
USER4=$(register_user "James Wilson" "j.wilson@email.com" "(555) 456-7890" "321 Elm Court, Springfield, IL 62704" "1952-05-30" "KLB-9056")
USER5=$(register_user "Helen Brown" "h.brown@email.com" "(555) 567-8901" "654 Birch Lane, Springfield, IL 62705" "1940-09-12" "KLB-3421")

echo "✅ Created 5 users"
echo ""

# Create devices
echo "📱 Creating devices..."
DEVICE1=$(create_device "$USER1" "pendant")
DEVICE2=$(create_device "$USER2" "mobile")
DEVICE3=$(create_device "$USER3" "pendant")
DEVICE4=$(create_device "$USER4" "wristband")
DEVICE5=$(create_device "$USER5" "pendant")

echo "✅ Created 5 devices"
echo ""

# Update device statuses
echo "⚡ Setting device statuses..."
update_device "$DEVICE1" "online" 78 "strong"
update_device "$DEVICE2" "online" 45 "medium"
update_device "$DEVICE3" "offline" 12 "weak"
update_device "$DEVICE4" "online" 8 "strong"
update_device "$DEVICE5" "online" 92 "strong"

echo "✅ Updated device statuses"
echo ""

echo "🎉 Database seeding complete!"
echo ""
echo "Summary:"
echo "  • 5 users created"
echo "  • 5 devices created"
echo "  • Devices have various statuses (online/offline)"
echo "  • Battery levels range from 8% to 92%"
echo ""
echo "You can now view the data at:"
echo "  • API: http://localhost:8080/api/users"
echo "  • Frontend: http://localhost:5173"