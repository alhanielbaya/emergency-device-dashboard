# Agent Guidelines

This is an emergency device monitoring dashboard with a React/Vite frontend and .NET 10.0 Web API backend.

## Project Structure

- `/client/` - React + TypeScript + Vite frontend
- `/server/Api/` - .NET 10.0 Web API backend

## Build Commands

### Client (TypeScript/React)

```bash
cd client
npm install          # Install dependencies
npm run dev          # Start development server (Vite)
npm run build        # Production build
npm run lint         # Run ESLint
npm run preview      # Preview production build
```

### Server (.NET)

```bash
cd server/Api
dotnet restore      # Restore NuGet packages
dotnet build         # Build the project
dotnet run           # Run development server
dotnet watch run     # Run with hot reload
```

### Database (Entity Framework)

```bash
cd server/Api
dotnet ef migrations add MigrationName    # Add migration
dotnet ef database update                 # Apply migrations
```

## Testing

**No test framework is currently configured.** To add tests:

- **Client**: Add Vitest or Jest with `npm install --save-dev vitest` or `npm install --save-dev jest`
- **Server**: Add xUnit with `dotnet add package xunit`

## Code Style Guidelines

### TypeScript/React (Client)

- **Type Safety**: Enable strict TypeScript settings (already configured in `tsconfig.app.json`)
- **Naming**:
  - PascalCase for components, interfaces, types: `DashboardContext`, `DeviceProps`
  - camelCase for variables, functions, hooks: `useDashboard`, `getDevices`
  - UPPER_SNAKE_CASE for constants
- **Imports**: Group imports by category:
  1. React imports
  2. Third-party libraries
  3. Local absolute imports (`@/` aliases or relative)
  4. Local relative imports
  5. Type imports (use `import type { ... }`)
- **Components**: Use function components with hooks, export at bottom
- **Error Handling**: Use try/catch with console.error for async operations; wrap API calls in service layer
- **File Extensions**: `.tsx` for components, `.ts` for utilities/types

### C# (.NET Server)

- **Naming**: PascalCase for classes, methods, properties; camelCase for parameters
- **Imports**: Use implicit usings; explicit usings at top organized alphabetically
- **DTOs**: Use `record` or `class` with init-only properties; prefer `string.Empty` over null
- **Controllers**: Return `ActionResult<T>`; use `[ApiController]`, `[Route]`, `[Authorize]` attributes
- **Error Handling**: Return appropriate status codes (BadRequest, NotFound, Unauthorized)
- **Async**: Use `async/await` with `Task<T>` return types; suffix methods with `Async`
- **DateTime**: Use `DateTime.UtcNow` consistently

## Key Patterns

### Frontend

- Use React Context for state management (`DashboardContext`)
- Custom hooks in separate files (`useDashboard`)
- Service layer for API calls (`api.ts`)
- Types defined in `src/types/index.ts`

### Backend

- Controllers inherit from `ControllerBase`
- Use DTOs for request/response objects
- Use `MappingExtensions` for entity-to-DTO conversion
- Entity Framework Core with PostgreSQL
- JWT authentication with `[Authorize]` attribute

## Environment Setup

- Client runs on port 5173 (Vite default)
- Server runs on port 5280
- CORS configured for `http://localhost:5173`
- Requires PostgreSQL database connection string in appsettings.Development.json
