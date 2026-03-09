# Emergency Device Monitoring Dashboard

This project is an emergency device monitoring dashboard with a React/Vite frontend and a .NET 10.0 Web API backend.

## Project Structure

- `/client/` - React + TypeScript + Vite frontend
- `/server/Api/` - .NET 10.0 Web API backend

## Getting Started

### Prerequisites

- Node.js (LTS recommended)
- .NET SDK 10.0
- PostgreSQL

### Client Setup

```bash
cd client
npm install
npm run dev
```

The client application will be accessible at `http://localhost:5173`.

### Server Setup

1. Configure your PostgreSQL connection string in `server/Api/appsettings.Development.json`:

   ```json
   {
     "ConnectionStrings": {
       "DefaultConnection": "Host=localhost;Port=5432;Database=emergency_devices;Username=your_user;Password=your_password"
     },
     "Jwt": {
       "Issuer": "EmergencyDeviceDashboard",
       "Audience": "EmergencyDeviceDashboard",
       "Key": "YourSuperSecretJwtKeyWhichIsAtLeast32CharactersLong"
     },
     "Cors": {
       "AllowedOrigins": "http://localhost:5173"
     }
   }
   ```

2. Run database migrations:

   ```bash
   cd server/Api
   dotnet ef database update
   ```

3. Start the server:

   ```bash
   cd server/Api
   dotnet run
   ```

The server API will be accessible at `http://localhost:5280`.

## Build Commands

### Client (TypeScript/React)

```bash
cd client
npm run build        # Production build
npm run lint         # Run ESLint
```

### Server (.NET)

```bash
cd server/Api
dotnet build         # Build the project
```
