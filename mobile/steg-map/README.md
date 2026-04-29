# STEG Technician Mobile App (Flutter)

This Flutter app is built for technicians and connects to the Laravel backend in `steg-geolocation`.

## Implemented

- Login with Laravel Sanctum token (`/api/mobile/login`)
- Auto session restore with local token storage
- Active missions list (`/api/mobile/missions/active`)
- Completed missions list (`/api/mobile/missions/completed`)
- Mission details (`/api/mobile/missions/{id}`)
- Notifications feed (`/api/mobile/notifications`)
- Mission time actions (`/api/mobile/missions/{id}/time-log`)
- Logout (`/api/mobile/logout`)

## Run

1. Install Flutter SDK.
2. From `steg-map`, run:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/mobile
```

Use `10.0.2.2` for Android emulator when Laravel runs on your machine.
For physical devices, replace with your local LAN IP, for example:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api/mobile
```

## Backend reminder

Make sure Laravel serves API and DB migrations are up:

```bash
php artisan migrate
php artisan serve
```

And ensure your test user has role `Technicien` and `active = true`.
