# MVP Product Description

## Working name
Dubai Heat Safety Companion

## Problem
People working or spending time outdoors in Dubai need more actionable information than a citywide temperature reading. Environmental conditions vary, exposure accumulates over time, and users need practical prompts to take precautions.

## MVP audience
Start with adults who spend time outdoors, especially delivery, maintenance, landscaping and construction workers. The prototype is not an employer surveillance system and does not replace formal workplace controls.

## MVP promise
Show local model-estimated weather conditions, help a user track an outdoor session, and surface conservative heat-safety reminders.

## In scope
1. Foreground GPS location.
2. Current weather conditions from Open-Meteo.
3. Clear source and timestamp.
4. Session start, pause, resume and stop.
5. Elapsed session timer.
6. Refreshable weather snapshot during a session.
7. Simple advisory copy, clearly marked as non-medical and non-validated.
8. Demo fallback for offline UI testing.

## Out of scope for first MVP
- Heatstroke prediction or countdown.
- Validated WBGT/TWL calculation.
- Continuous background GPS.
- Employer monitoring dashboard.
- Street-level heat mapping.
- Claims that the app can determine whether a particular worker is safe to continue working.

## Success criteria
- A new user can retrieve current conditions in under 10 seconds with location permission.
- A user can start, pause, resume and end a session.
- API failure produces a clear error or labelled demo mode, not fabricated live data.
- Every weather reading includes source and observation time.
- No screen claims to predict heatstroke or guarantee safety.
