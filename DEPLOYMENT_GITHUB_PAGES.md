# Deploying Frontend to GitHub Pages

This guide explains how to deploy the Emergency Device Dashboard frontend to GitHub Pages.

## Prerequisites

- GitHub account
- Git installed locally
- GitHub repository created

## Deployment Steps

### Step 1: Prepare Your Repository

1. Create a new repository on GitHub (e.g., `emergency-device-dashboard`)

2. Initialize git and push your code:
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/YOUR_USERNAME/emergency-device-dashboard.git
   git push -u origin main
   ```

### Step 2: Update Configuration for Production

1. Open `client/vite.config.ts` and ensure the base URL is set correctly:
   ```typescript
   base: "/emergency-device-dashboard/",  // Use your repo name with trailing slash
   ```

### Step 3: Build the Frontend

1. Navigate to the client directory:
   ```bash
   cd client
   ```

2. Install dependencies (if not already):
   ```bash
   npm install
   ```

3. Build the project:
   ```bash
   npm run build
   ```

This creates a `dist` folder with the production-ready files.

### Step 4: Configure GitHub Pages

1. Go to your repository on GitHub

2. Navigate to **Settings** > **Pages** (left sidebar)

3. Under **Build and deployment**:
   - **Source**: Select "Deploy from a branch"
   - **Branch**: Select `gh-pages`
   - **Folder**: Select `/ (root)`

4. Click **Save**

### Step 5: Set Up GitHub Actions (Optional - Recommended)

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy to GitHub Pages

on:
  push:
    branches: [main]

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: "pages"
  cancel-in-progress: false

jobs:
  deploy:
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node
        uses: actions/setup-node@v4
        with:
          node-version: "20"
          cache: "npm"
          cache-dependency-path: client/package-lock.json

      - name: Install dependencies
        run: |
          cd client
          npm ci

      - name: Build
        run: |
          cd client
          npm run build

      - name: Setup Pages
        uses: actions/configure-pages@v4

      - name: Upload artifact
        uses: actions/upload-pages-artifact@v3
        with:
          path: client/dist

      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v4
```

### Step 6: Update API URL

For production, you need to tell the frontend where your API is located. Create a `.env.production` file in the `client` folder:

```bash
VITE_API_URL=https://your-api-server.com
VITE_BASE_URL=/emergency-device-dashboard/
```

Then rebuild and deploy.

## Accessing Your Deployed App

After deployment, your app will be available at:
```
https://YOUR_USERNAME.github.io/emergency-device-dashboard/
```

## Troubleshooting

### CORS Issues

If you get CORS errors, ensure your API server allows requests from your GitHub Pages URL:
- Update `Cors:AllowedOrigins` in your server configuration to include your GitHub Pages URL

### API Not Connecting

1. Verify the `VITE_API_URL` environment variable is set correctly
2. Check that your API server is running and accessible
3. Ensure CORS is configured on your API server

### Build Errors

1. Clear node_modules and reinstall:
   ```bash
   cd client
   rm -rf node_modules
   npm install
   ```

2. Check for TypeScript errors:
   ```bash
   npm run build
   ```
