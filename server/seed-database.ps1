# Database Seeding Script for Emergency Device Dashboard
# This script populates the API with mock data

$API_URL = "http://localhost:8080"
Write-Host "🌱 Seeding database with mock data..." -ForegroundColor Green
Write-Host ""

# Function to make API requests
function Invoke-ApiRequest {
    param(
        [string]$Method,
        [string]$Endpoint,
        [object]$Body,
        [string]$Token = ""
    )
    
    $headers = @{
        "Content-Type" = "application/json"
    }
    
    if ($Token) {
        $headers["Authorization"] = "Bearer $Token"
    }
    
    try {
        if ($Body) {
            $jsonBody = $Body | ConvertTo-Json -Depth 10
            return Invoke-RestMethod -Uri "$API_URL$Endpoint" -Method $Method -Headers $headers -Body $jsonBody
        } else {
            return Invoke-RestMethod -Uri "$API_URL$Endpoint" -Method $Method -Headers $headers
        }
    } catch {
        Write-Host "Error: $_" -ForegroundColor Red
        return $null
    }
}

# First, login as admin to get a token
Write-Host "🔑 Getting admin token..." -ForegroundColor Yellow
$loginBody = @{
    email = "1@example.com"
    password = "123"
}

try {
    $loginResponse = Invoke-RestMethod -Uri "$API_URL/api/auth/login" -Method POST -ContentType "application/json" -Body ($loginBody | ConvertTo-Json)
    $ADMIN_TOKEN = $loginResponse.token
    Write-Host "✅ Got admin token" -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to login. Make sure the user 1@example.com exists." -ForegroundColor Red
    Write-Host "Creating admin user first..." -ForegroundColor Yellow
    
    # Create admin user
    $adminBody = @{
        name = "Admin User"
        email = "1@example.com"
        password = "123"
        phone = "123-456-7890"
        address = "123 Admin St"
        dateOfBirth = "2000-01-01T00:00:00Z"
        lockboxCode = "ADMIN001"
        emergencyContacts = @()
        medicalConditions = @()
        medications = @()
        notes = ""
    }
    
    try {
        $regResponse = Invoke-RestMethod -Uri "$API_URL/api/auth/register" -Method POST -ContentType "application/json" -Body ($adminBody | ConvertTo-Json -Depth 10)
        $ADMIN_TOKEN = $regResponse.token
        Write-Host "✅ Created admin user and got token" -ForegroundColor Green
    } catch {
        Write-Host "❌ Failed to create admin user: $_" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# Register users
Write-Host "👥 Creating users..." -ForegroundColor Yellow

$users = @(
    @{
        name = "Margaret Johnson"
        email = "margaret.j@email.com"
        phone = "(555) 123-4567"
        address = "123 Oak Street, Springfield, IL 62701"
        dateOfBirth = "1945-03-15"
        lockboxCode = "KLB-4521"
        emergencyContacts = @()
        medicalConditions = @("Heart Disease", "Diabetes Type 2")
        medications = @("Lisinopril 10mg", "Metformin 500mg")
        notes = "Mild hearing impairment. Uses reading glasses."
    },
    @{
        name = "Harold Thompson"
        email = "h.thompson@email.com"
        phone = "(555) 234-5678"
        address = "456 Maple Avenue, Springfield, IL 62702"
        dateOfBirth = "1950-07-22"
        lockboxCode = "KLB-7834"
        emergencyContacts = @()
        medicalConditions = @("Arthritis", "COPD")
        medications = @("Celebrex 200mg", "Spiriva Inhaler")
        notes = "Mobile device user. Frequently travels."
    },
    @{
        name = "Dorothy Martinez"
        email = "d.martinez@email.com"
        phone = "(555) 345-6789"
        address = "789 Pine Road, Springfield, IL 62703"
        dateOfBirth = "1938-11-08"
        lockboxCode = "KLB-2198"
        emergencyContacts = @()
        medicalConditions = @("Alzheimers", "Heart Failure", "Pacemaker")
        medications = @("Digoxin 0.125mg", "Furosemide 40mg", "Donepezil 10mg")
        notes = "Requires immediate response. Pacemaker implanted 2022."
    },
    @{
        name = "James Wilson"
        email = "j.wilson@email.com"
        phone = "(555) 456-7890"
        address = "321 Elm Court, Springfield, IL 62704"
        dateOfBirth = "1952-05-30"
        lockboxCode = "KLB-9056"
        emergencyContacts = @()
        medicalConditions = @("Parkinsons", "Diabetes Type 1")
        medications = @("Carbidopa-Levodopa", "Insulin Lantus")
        notes = "Tremors affect button pressing."
    },
    @{
        name = "Helen Brown"
        email = "h.brown@email.com"
        phone = "(555) 567-8901"
        address = "654 Birch Lane, Springfield, IL 62705"
        dateOfBirth = "1940-09-12"
        lockboxCode = "KLB-3421"
        emergencyContacts = @()
        medicalConditions = @("Osteoporosis", "History of Falls")
        medications = @("Alendronate 70mg", "Calcium + Vitamin D")
        notes = "High fall risk. Bed sensor installed."
    }
)

$userIds = @()
foreach ($user in $users) {
    try {
        $user.dateOfBirth = $user.dateOfBirth + "T00:00:00Z"
        $response = Invoke-RestMethod -Uri "$API_URL/api/auth/register" -Method POST -ContentType "application/json" -Body ($user | ConvertTo-Json -Depth 10)
        $userIds += $response.user.id
        Write-Host "  ✅ Created user: $($user.name)" -ForegroundColor Gray
    } catch {
        Write-Host "  ⚠️  User may already exist: $($user.name)" -ForegroundColor Yellow
    }
}

Write-Host "✅ Users created" -ForegroundColor Green
Write-Host ""

# Get all users to get their IDs
Write-Host "📋 Fetching user list..." -ForegroundColor Yellow
try {
    $allUsers = Invoke-RestMethod -Uri "$API_URL/api/users" -Method GET -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN" }
    Write-Host "✅ Found $($allUsers.Count) users" -ForegroundColor Green
} catch {
    Write-Host "❌ Failed to fetch users: $_" -ForegroundColor Red
    exit 1
}

# Create devices
Write-Host ""
Write-Host "📱 Creating devices..." -ForegroundColor Yellow

$deviceTypes = @("pendant", "mobile", "wristband")
$devicesCreated = 0

foreach ($user in $allUsers) {
    if ($user.email -eq "1@example.com") { continue }  # Skip admin
    
    $deviceType = $deviceTypes[(Get-Random -Maximum $deviceTypes.Length)]
    
    $deviceBody = @{
        userId = $user.id
        type = $deviceType
    }
    
    try {
        $device = Invoke-RestMethod -Uri "$API_URL/api/devices" -Method POST -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN"; "Content-Type" = "application/json" } -Body ($deviceBody | ConvertTo-Json)
        
        # Update device with random status
        $statuses = @("online", "offline")
        $signals = @("strong", "medium", "weak")
        $status = $statuses[(Get-Random -Maximum $statuses.Length)]
        $signal = $signals[(Get-Random -Maximum $signals.Length)]
        $battery = Get-Random -Minimum 5 -Maximum 100
        
        $updateBody = @{
            status = $status
            batteryLevel = $battery
            signalStrength = $signal
        }
        
        Invoke-RestMethod -Uri "$API_URL/api/devices/$($device.id)" -Method PUT -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN"; "Content-Type" = "application/json" } -Body ($updateBody | ConvertTo-Json) | Out-Null
        
        Write-Host "  ✅ Created device for: $($user.name) ($deviceType, $status, battery: $battery)" -ForegroundColor Gray
        $devicesCreated++
    } catch {
        Write-Host "  ❌ Failed to create device for $($user.name): $_" -ForegroundColor Red
    }
}

Write-Host "✅ Created $devicesCreated devices" -ForegroundColor Green
Write-Host ""

# Summary
Write-Host "🎉 Database seeding complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Summary:" -ForegroundColor Cyan
Write-Host "  - Users created: $($allUsers.Count)"
Write-Host "  - Devices created: $devicesCreated"
Write-Host "  - Various device statuses (online/offline)"
Write-Host "  - Battery levels ranging from 5 percent to 100 percent"
Write-Host ""
Write-Host "You can now view the data at:" -ForegroundColor Cyan
Write-Host "  - API: http://localhost:8080/api/users"
Write-Host "  - Frontend: http://localhost:5173"