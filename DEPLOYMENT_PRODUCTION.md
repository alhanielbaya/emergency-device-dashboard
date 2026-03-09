# Emergency Device Dashboard - Complete Production Deployment Guide

This guide covers deploying all three components of the Emergency Device Dashboard:
1. **Database** (AWS RDS PostgreSQL)
2. **API Server** (AWS VPS/EC2)
3. **Frontend** (GitHub Pages)

---

## Prerequisites

- AWS Account
- GitHub Account
- Domain name (optional, for custom SSL)

---

## Part 1: Database (AWS RDS)

### Step 1.1: Create RDS PostgreSQL Instance

1. Log in to AWS Console
2. Navigate to **RDS** > **Create database**
3. Select:
   - **Engine**: PostgreSQL
   - **Version**: PostgreSQL 16.x (or latest)
   - **Templates**: Free tier (or Dev/Test for production)
4. Configure:
   - **DB instance identifier**: `emergency-dashboard`
   - **Master username**: `postgres`
   - **Master password**: Create a strong password
5. Under **Additional settings**:
   - **Initial database name**: `emergency_dashboard`
6. Create the instance (wait 5-10 minutes)

### Step 1.2: Configure Security Group

1. Go to **RDS** > **Databases** > Your instance
2. Click on the **Security group** link
3. Add inbound rule:
   - **Type**: PostgreSQL
   - **Port**: 5432
   - **Source**: Your API server's IP (or CIDR range)

### Step 1.3: Run Database Schema

1. Navigate to `database/` folder
2. Edit `setup.bat` (Windows) or `setup.sh` (Linux) with your RDS credentials:
   ```bash
   DB_HOST=your-rds-endpoint.xxxx.us-east-1.rds.amazonaws.com
   DB_PASSWORD=your_secure_password
   ```
3. Run the setup script

Your database endpoint will be: `emergency-dashboard.xxxx.us-east-1.rds.amazonaws.com`

---

## Part 2: API Server (AWS VPS/EC2)

### Step 2.1: Launch EC2 Instance

1. Go to **EC2** > **Launch Instance**
2. Configure:
   - **Name**: `emergency-dashboard-api`
   - **Amazon Machine Image**: Ubuntu Server 22.04 LTS (Free tier eligible)
   - **Instance type**: t3.micro (or larger for production)
   - **Key pair**: Create or select existing
3. Configure security group:
   - **Type**: Custom TCP
   - **Port**: 8080
   - **Source**: Anywhere (0.0.0.0/0) or your specific IP
4. Launch and connect via SSH

### Step 2.2: Install .NET and Deploy API

1. Install .NET SDK:
   ```bash
   sudo apt update
   sudo apt install -y dotnet-sdk-10.0
   ```

2. Clone your repository:
   ```bash
   cd /var/www
   sudo git clone https://github.com/YOUR_USERNAME/emergency-device-dashboard.git
   cd emergency-device-dashboard/server/Api
   ```

3. Set environment variables:
   ```bash
   export ConnectionStrings__DefaultConnection="Host=YOUR_RDS_ENDPOINT;Port=5432;Database=emergency_dashboard;Username=postgres;Password=YOUR_PASSWORD"
   export Jwt__Key="YourSuperSecretKeyThatIsAtLeast32CharactersLong!"
   export Jwt__Issuer="EmergencyDeviceDashboard"
   export Jwt__Audience="EmergencyDeviceDashboard"
   export Cors__AllowedOrigins="https://YOUR_USERNAME.github.io,https://your-custom-domain.com"
   export Admin__Secret="YourAdminSecretKey2024!"
   ```

4. Build and run:
   ```bash
   dotnet restore
   dotnet build
   dotnet run --urls "http://0.0.0.0:8080"
   ```

### Step 2.3: Set Up as System Service (Production)

1. Create service file:
   ```bash
   sudo nano /etc/systemd/system/emergency-dashboard.service
   ```

2. Add content:
   ```ini
   [Unit]
   Description=Emergency Device Dashboard API
   
   [Service]
   WorkingDirectory=/var/www/emergency-device-dashboard/server/Api
   ExecStart=/usr/bin/dotnet run --urls "http://0.0.0.0:8080"
   Restart=always
   RestartSec=10
   User=ubuntu
   Environment=ConnectionStrings__DefaultConnection="Host=YOUR_RDS_ENDPOINT;Port=5432;Database=emergency_dashboard;Username=postgres;Password=YOUR_PASSWORD"
   Environment=Jwt__Key="YourSuperSecretKeyThatIsAtLeast32CharactersLong!"
   Environment=Jwt__Issuer="EmergencyDeviceDashboard"
   Environment=Jwt__Audience="EmergencyDeviceDashboard"
   Environment=Cors__AllowedOrigins="https://YOUR_USERNAME.github.io"
   Environment=Admin__Secret="YourAdminSecretKey2024!"
   
   [Install]
   WantedBy=multi-user.target
   ```

3. Enable and start:
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable emergency-dashboard
   sudo systemctl start emergency-dashboard
   ```

Your API will be available at: `http://YOUR_EC2_PUBLIC_IP:8080`

---

## Part 3: Frontend (GitHub Pages)

### Step 3.1: Configure for Production

1. Create `client/.env.production`:
   ```bash
   VITE_API_URL=http://YOUR_EC2_PUBLIC_IP:8080
   VITE_BASE_URL=/emergency-device-dashboard/
   ```

2. Update CORS on API server to include your GitHub Pages URL

### Step 3.2: Deploy to GitHub Pages

1. Push your code to GitHub
2. Go to repository **Settings** > **Pages**
3. Configure:
   - **Source**: Deploy from a branch
   - **Branch**: `gh-pages` (or create it from `/docs`)
   - **Folder**: `/ (root)`

4. Or use GitHub Actions (recommended):

Create `.github/workflows/deploy.yml`:
```yaml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node
        uses: actions/setup-node@v4
        with:
          node-version: "20"
          
      - name: Install and Build
        run: |
          cd client
          npm ci
          npm run build
          
      - name: Deploy to GitHub Pages
        uses: peaceiris/actions-gh-pages@v3
        with:
          github_token: ${{ secrets.GITHUB_TOKEN }}
          publish_dir: ./client/dist
```

Your frontend will be at: `https://YOUR_USERNAME.github.io/emergency-device-dashboard/`

---

## Connecting All Three Parts

### Architecture Diagram

```
┌─────────────────────────┐     ┌─────────────────────────┐     ┌─────────────────────────┐
│   GitHub Pages          │     │   AWS EC2 VPS           │     │   AWS RDS               │
│   (Frontend)            │────▶│   (.NET API Server)     │────▶│   (PostgreSQL)          │
│   https://...github.io │     │   http://IP:8080        │     │                         │
└─────────────────────────┘     └─────────────────────────┘     └─────────────────────────┘
```

### Environment Variable Summary

**On API Server:**
| Variable | Example Value |
|----------|--------------|
| `ConnectionStrings__DefaultConnection` | `Host=rds-endpoint;Port=5432;Database=emergency_dashboard;Username=postgres;Password=xxx` |
| `Jwt__Key` | `YourSuperSecretKeyThatIsAtLeast32CharactersLong!` |
| `Jwt__Issuer` | `EmergencyDeviceDashboard` |
| `Jwt__Audience` | `EmergencyDeviceDashboard` |
| `Cors__AllowedOrigins` | `https://username.github.io` |
| `Admin__Secret` | `YourAdminSecretKey2024!` |

**On Frontend (.env.production):**
| Variable | Example Value |
|----------|--------------|
| `VITE_API_URL` | `http://YOUR_EC2_PUBLIC_IP:8080` |

---

## Testing the Deployment

1. **Test API Health:**
   ```
   http://YOUR_EC2_IP:8080/health
   ```

2. **Test Frontend:**
   ```
   https://YOUR_USERNAME.github.io/emergency-device-dashboard/
   ```

3. **Test Admin Registration:**
   - Go to the login page
   - Click "Admin Register" button (top right)
   - Enter admin details and the Admin Secret key
   - Login with the admin account

---

## Security Checklist

- [ ] RDS security group restricts access to API server IP only
- [ ] EC2 security group allows only necessary ports (22, 8080)
- [ ] Strong JWT key (32+ characters)
- [ ] Admin secret is unique and secure
- [ ] HTTPS enabled on frontend (GitHub Pages provides this)
- [ ] Consider adding AWS WAF for API protection
- [ ] Regular database backups enabled
- [ ] CloudWatch logging enabled

---

## Troubleshooting

### Frontend Can't Connect to API
1. Check if API is running: `curl http://localhost:8080/health`
2. Verify CORS settings on API server
3. Check security group allows port 8080

### Database Connection Failed
1. Verify RDS is in same VPC as EC2
2. Check security group inbound rules
3. Verify credentials in connection string

### Admin Registration Failed
1. Ensure `Admin__Secret` environment variable is set
2. Check API logs for errors

---

## Next Steps (Optional)

1. **Custom Domain**: Register a domain and configure SSL
2. **CI/CD**: Set up automatic deployments with GitHub Actions
3. **Monitoring**: Add CloudWatch metrics and alarms
4. **Backups**: Configure automated RDS snapshots
5. **SSL Certificate**: Use Let's Encrypt or AWS Certificate Manager
