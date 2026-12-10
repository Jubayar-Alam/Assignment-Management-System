# Assignment Management System — Frontend

The React 19 frontend for the Assignment & Submission Management System. It provides role-specific workflows for administrators, teachers and students and communicates with the ASP.NET Core API over JSON and JWT bearer authentication.

## Requirements

- Node.js 24
- npm 10 or later
- The backend API running at `https://localhost:5001` for local development

## Local development

From this directory:

```bash
npm ci
npm run dev
```

Open the Vite URL printed in the terminal (normally `http://localhost:5173`). The Vite development server proxies `/api` and `/health` to the local HTTPS API at `https://localhost:5001`.

If the API uses a different address, update the proxy target in `vite.config.js` and ensure that the API CORS policy allows the frontend origin.

## Quality checks

```bash
npm run lint
npm run build
npm audit --audit-level=high
```

## Docker Compose

The root-level Compose stack builds this frontend into an Nginx image. Nginx serves the production bundle and reverse-proxies `/api`, `/health` and `/swagger` to the backend service.

See the root [README](../README.md) for the full-stack setup, demo accounts and API configuration.
