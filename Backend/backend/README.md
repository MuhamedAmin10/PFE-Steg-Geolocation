# Backend App

Active backend is currently implemented in:

- `steg-geolocation/`

It now exposes mobile API endpoints under `/api/mobile/*` with Sanctum token auth.

## Key API endpoints

- `POST /api/mobile/login`
- `POST /api/mobile/logout`
- `GET /api/mobile/me`
- `GET /api/mobile/missions/active`
- `GET /api/mobile/missions/completed`
- `GET /api/mobile/missions/{mission}`
- `GET /api/mobile/notifications`
- `POST /api/mobile/missions/{mission}/time-log`
- `POST /api/mobile/missions/{mission}/verify-qr`
