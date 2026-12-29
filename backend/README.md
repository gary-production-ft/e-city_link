# Nashik Transit Backend

Node.js + TypeScript API backed by PostgreSQL + PostGIS, with swappable adapters and built-in simulators.

## Quick Start (Clean Machine)

1. Copy environment config:
   ```bash
   cp .env.example .env
   ```
2. Start PostgreSQL + PostGIS:
   ```bash
   docker compose up -d
   ```
3. Install dependencies, run migrations, and start the server:
   ```bash
   npm install
   npm run migrate
   npm run dev
   ```
4. Run tests:
   ```bash
   npm test
   ```
