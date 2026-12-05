"""
Dubai Heat Safety Companion API.

The API normalizes Open-Meteo current conditions. It deliberately does not
claim to estimate an individual's probability or time-to-heatstroke.
"""
from datetime import datetime, timezone
import os
from typing import Optional

import httpx
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

APP_NAME = os.getenv("APP_NAME", "Dubai Heat Safety API")
WEATHER_URL = os.getenv(
    "OPEN_METEO_BASE_URL",
    "https://api.open-meteo.com/v1/forecast",
)

app = FastAPI(
    title=APP_NAME,
    description="Environmental weather data for a heat-safety companion MVP.",
    version="0.1.0",
)

# Development convenience. Restrict origins to your app's hosting domain
# when deploying a browser-based client.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["*"],
)


class HeatReading(BaseModel):
    latitude: float
    longitude: float
    temperature_c: Optional[float] = None
    relative_humidity_pct: Optional[float] = None
    apparent_temperature_c: Optional[float] = None
    wind_speed_kmh: Optional[float] = None
    observed_at: Optional[str] = None
    timezone: str = "auto"
    source: str = "Open-Meteo"
    source_type: str = "weather-model estimate"
    advisory: str
    advisory_note: str


def advisory_for(apparent_temp: Optional[float]) -> tuple[str, str]:
    """
    Demonstration-only UI bands.

    These are NOT a validated WBGT/TWL assessment, medical thresholds, or
    worker-specific safe-work limits. Replace this function only after
    professional review and local validation.
    """
    if apparent_temp is None:
        return (
            "Unknown",
            "Conditions unavailable. Do not infer that outdoor work is safe.",
        )
    if apparent_temp >= 45:
        return (
            "Very high apparent heat",
            "Consider moving to a cool area and following workplace heat controls.",
        )
    if apparent_temp >= 40:
        return (
            "High apparent heat",
            "Take heat precautions and follow workplace rest and hydration guidance.",
        )
    if apparent_temp >= 32:
        return (
            "Elevated apparent heat",
            "Plan for shade, breaks and appropriate hydration.",
        )
    return (
        "Lower apparent heat",
        "Heat can still be hazardous during strenuous work or direct sun.",
    )


@app.get("/health")
async def health():
    return {"status": "ok", "service": APP_NAME}


@app.get("/api/heat/current", response_model=HeatReading)
async def current_heat(
    lat: float = Query(..., ge=-90, le=90),
    lon: float = Query(..., ge=-180, le=180),
):
    params = {
        "latitude": lat,
        "longitude": lon,
        "current": (
            "temperature_2m,relative_humidity_2m,apparent_temperature,"
            "wind_speed_10m"
        ),
        "timezone": "auto",
    }
    try:
        async with httpx.AsyncClient(timeout=12.0) as client:
            response = await client.get(WEATHER_URL, params=params)
            response.raise_for_status()
            payload = response.json()
    except (httpx.HTTPError, ValueError) as exc:
        raise HTTPException(
            status_code=502,
            detail="Weather provider is temporarily unavailable. Try again later.",
        ) from exc

    current = payload.get("current") or {}
    apparent = current.get("apparent_temperature")
    advisory, note = advisory_for(apparent)

    return HeatReading(
        latitude=lat,
        longitude=lon,
        temperature_c=current.get("temperature_2m"),
        relative_humidity_pct=current.get("relative_humidity_2m"),
        apparent_temperature_c=apparent,
        wind_speed_kmh=current.get("wind_speed_10m"),
        observed_at=current.get("time"),
        timezone=payload.get("timezone", "auto"),
        advisory=advisory,
        advisory_note=note,
    )
