# API contract

## GET /health
Returns service health.

## GET /api/heat/current?lat=25.2048&lon=55.2708
Returns:
- `temperature_c`
- `relative_humidity_pct`
- `apparent_temperature_c`
- `wind_speed_kmh`
- `observed_at`
- `source`
- `source_type`
- `advisory`
- `advisory_note`

Coordinates are validated by FastAPI. The service requests current variables from Open-Meteo and normalizes the response.

## Future extension ideas
- `POST /api/sessions` to persist a session with user consent.
- `POST /api/sessions/{id}/samples` to append timestamped samples.
- `GET /api/heat/grid` for a coarse grid, after defining caching and provider request limits.
- `GET /api/cooling-points` for verified public cooling locations.

Do not add persistence until you have a privacy model, retention policy and deletion mechanism.
