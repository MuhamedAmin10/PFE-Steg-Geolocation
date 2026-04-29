# Technician Mobile App (Basic)

A basic Expo React Native app for field technicians.

## Features

- Login with API token auth (`/api/mobile/login`)
- Poll technician notifications (`/api/mobile/notifications`)
- View active missions (`/api/mobile/missions/active`)
- Open mission location in Google Maps
- View mission details

## Setup

1. Install dependencies:
   - `npm install`
2. Start app:
   - `npm run start`
3. Update API base URL in `src/api.js`:
   - Android emulator: `http://10.0.2.2:8000/api/mobile`
   - Physical device: `http://<your-pc-lan-ip>:8000/api/mobile`

## Notes

- Backend must run from `steg-geolocation/`.
- This app is intentionally minimal for quick field deployment.
