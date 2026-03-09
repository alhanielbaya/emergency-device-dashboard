# Add more mock data to reach 10+ of each table
$API_URL = "http://localhost:8080"
Write-Host "Adding more mock data to database..."
Write-Host ""

# Get admin token
$loginBody = @{
    email = "1@example.com"
    password = "123"
}

$loginResponse = Invoke-RestMethod -Uri "$API_URL/api/auth/login" -Method POST -ContentType "application/json" -Body ($loginBody | ConvertTo-Json)
$ADMIN_TOKEN = $loginResponse.token
Write-Host "Got admin token"

# Get existing users
$allUsers = Invoke-RestMethod -Uri "$API_URL/api/users" -Method GET -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN" }
Write-Host "Found $($allUsers.Count) existing users"

# Create more users (need 3 more for 10 total)
Write-Host ""
Write-Host "Creating additional users..."

$newUsers = @(
    @{
        name = "Robert Garcia"
        email = "r.garcia@email.com"
        phone = "(555) 678-9012"
        address = "987 Cedar Drive, Springfield, IL 62706"
        dateOfBirth = "1948-02-28"
        lockboxCode = "KLB-8765"
        emergencyContacts = @()
        medicalConditions = @("Hypertension", "High Cholesterol")
        medications = @("Lisinopril 20mg", "Atorvastatin 40mg")
        notes = "Active walker. Goes to park daily."
    },
    @{
        name = "Elizabeth Taylor"
        email = "e.taylor@email.com"
        phone = "(555) 789-0123"
        address = "147 Birch Street, Springfield, IL 62707"
        dateOfBirth = "1955-06-15"
        lockboxCode = "KLB-5432"
        emergencyContacts = @()
        medicalConditions = @("COPD", "Sleep Apnea")
        medications = @(" Spiriva", "Ventolin Inhaler", "Melatonin")
        notes = "Uses oxygen at night. Daughter visits daily."
    },
    @{
        name = "Michael Chen"
        email = "m.chen@email.com"
        phone = "(555) 890-1234"
        address = "258 Walnut Avenue, Springfield, IL 62708"
        dateOfBirth = "1960-11-20"
        lockboxCode = "KLB-3210"
        emergencyContacts = @()
        medicalConditions = @("Type 2 Diabetes", "Retinitis Pigmentosa")
        medications = @("Metformin 1000mg", "Vitamin A")
        notes = "Blind in one eye. Very independent."
    }
)

foreach ($user in $newUsers) {
    try {
        $user.dateOfBirth = $user.dateOfBirth + "T00:00:00Z"
        $response = Invoke-RestMethod -Uri "$API_URL/api/auth/register" -Method POST -ContentType "application/json" -Body ($user | ConvertTo-Json -Depth 10)
        Write-Host "  Created user: $($user.name)"
    } catch {
        Write-Host "  User may already exist: $($user.name)"
    }
}

# Refresh user list
$allUsers = Invoke-RestMethod -Uri "$API_URL/api/users" -Method GET -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN" }
Write-Host "Total users: $($allUsers.Count)"

# Create devices for new users
Write-Host ""
Write-Host "Creating devices for new users..."

foreach ($user in $allUsers) {
    if ($user.email -eq "1@example.com") { continue }
    
    # Check if user already has a device
    $devices = Invoke-RestMethod -Uri "$API_URL/api/devices" -Method GET -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN" }
    $hasDevice = $devices | Where-Object { $_.userId -eq $user.id }
    
    if (-not $hasDevice) {
        $deviceTypes = @("pendant", "mobile", "wristband")
        $deviceType = $deviceTypes[(Get-Random -Maximum $deviceTypes.Length)]
        
        $deviceBody = @{
            userId = $user.id
            type = $deviceType
        }
        
        $device = Invoke-RestMethod -Uri "$API_URL/api/devices" -Method POST -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN"; "Content-Type" = "application/json" } -Body ($deviceBody | ConvertTo-Json)
        
        # Update with random status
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
        
        Write-Host "  Created device for: $($user.name)"
    }
}

# Get all devices
$devices = Invoke-RestMethod -Uri "$API_URL/api/devices" -Method GET -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN" }
Write-Host "Total devices: $($devices.Count)"

# Create alerts
Write-Host ""
Write-Host "Creating alerts..."

$alertTypes = @("sos", "fall", "low_battery", "offline", "heartbeat_timeout")
$severities = @("critical", "warning", "info")

$alertMessages = @{
    "sos" = "SOS Alert triggered - Immediate response required"
    "fall" = "Fall detected - Checking on user status"
    "low_battery" = "Device battery critically low"
    "offline" = "Device offline - Connection lost"
    "heartbeat_timeout" = "No heartbeat signal received"
}

# Get users that have devices
$usersWithDevices = $allUsers | Where-Object { $devices.userId -contains $_.id }

foreach ($user in $usersWithDevices) {
    $userDevice = $devices | Where-Object { $_.userId -eq $user.id } | Select-Object -First 1
    
    # Create 1-2 alerts per user
    $numAlerts = Get-Random -Minimum 1 -Maximum 3
    
    for ($i = 0; $i -lt $numAlerts; $i++) {
        $alertType = $alertTypes[(Get-Random -Maximum $alertTypes.Length)]
        $severity = $severities[(Get-Random -Maximum $severities.Length)]
        
        $alertBody = @{
            deviceId = $userDevice.id
            userId = $user.id
            type = $alertType
            severity = $severity
            message = $alertMessages[$alertType]
            timestamp = (Get-Date).AddMinutes(-(Get-Random -Minimum 1 -Maximum 120)).ToUniversalTime().ToString("o")
            acknowledged = $false
        }
        
        try {
            Invoke-RestMethod -Uri "$API_URL/api/alerts" -Method POST -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN"; "Content-Type" = "application/json" } -Body ($alertBody | ConvertTo-Json) | Out-Null
            Write-Host "  Created alert for: $($user.name) - $alertType ($severity)"
        } catch {
            Write-Host "  Failed to create alert for $($user.name)"
        }
    }
}

# Get all alerts
$alerts = Invoke-RestMethod -Uri "$API_URL/api/alerts" -Method GET -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN" }
Write-Host "Total alerts: $($alerts.Count)"

# Create log entries
Write-Host ""
Write-Host "Creating log entries..."

$logLevels = @("info", "warning", "error", "critical")
$logCategories = @("device", "alert", "acknowledge", "system", "user")

$logMessages = @{
    "device" = @("Device status updated", "Battery level checked", "Signal strength measured", "Firmware update available")
    "alert" = @("Alert generated", "Alert escalated to critical", "Alert requires attention", "Alert auto-created")
    "acknowledge" = @("Alert acknowledged by dispatcher", "User confirmed okay", "Family member notified", "Emergency services contacted")
    "system" = @("System health check passed", "Database backup completed", "API response time normal", "Security scan completed")
    "user" = @("User profile updated", "Emergency contact added", "Medication list updated", "Device assigned to user")
}

for ($i = 0; $i -lt 20; $i++) {
    $randomUser = $usersWithDevices[(Get-Random -Maximum $usersWithDevices.Count)]
    $randomDevice = $devices | Where-Object { $_.userId -eq $randomUser.id } | Select-Object -First 1
    
    $category = $logCategories[(Get-Random -Maximum $logCategories.Count)]
    $level = $logLevels[(Get-Random -Maximum $logLevels.Count)]
    $message = $logMessages[$category][(Get-Random -Maximum $logMessages[$category].Count)]
    
    $logBody = @{
        timestamp = (Get-Date).AddMinutes(-(Get-Random -Minimum 1 -Maximum 500)).ToUniversalTime().ToString("o")
        level = $level
        category = $category
        message = "$message - $($randomUser.name)"
        userId = $randomUser.id
        deviceId = $randomDevice.id
        details = "Additional details for this log entry"
    }
    
    try {
        Invoke-RestMethod -Uri "$API_URL/api/logs" -Method POST -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN"; "Content-Type" = "application/json" } -Body ($logBody | ConvertTo-Json) | Out-Null
    } catch {
        # Silently continue
    }
}

Write-Host "  Created 20 log entries"

# Get all logs
$logs = Invoke-RestMethod -Uri "$API_URL/api/logs?limit=100" -Method GET -Headers @{ "Authorization" = "Bearer $ADMIN_TOKEN" }
Write-Host "Total logs: $($logs.Count)"

# Summary
Write-Host ""
Write-Host "=========================================="
Write-Host "Database seeding complete!"
Write-Host "=========================================="
Write-Host "Users:    $($allUsers.Count)"
Write-Host "Devices:  $($devices.Count)"
Write-Host "Alerts:   $($alerts.Count)"
Write-Host "Logs:     $($logs.Count)"
Write-Host "=========================================="