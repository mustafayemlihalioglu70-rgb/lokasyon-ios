# Lokasyon Engineering Handbook
# 07_LIVING_CITY_ENGINE.md

# Objective

Living City Engine is the visual layer that makes every city feel alive.

It never changes business logic or map data.
It only enriches the user's perception of the environment.

---

# Design Principles

- Lightweight
- GPU friendly
- Optional animations
- No interaction blocking
- Consistent FPS

---

# Architecture

```text
Weather Service
        │
        ▼
Living City Controller
        │
        ├── Weather Layer
        ├── Day/Night Layer
        ├── Season Layer
        ├── City Score Layer
        └── Overlay Renderer
```

---

# Data Source

Weather data is fetched from a single weather provider.

Refresh policy:

- App launch
- Significant location change (>5 km)
- Every 30 minutes while app is active

Cache last successful response.

---

# Weather States

Supported:

- Sunny
- Cloudy
- Rain
- Snow
- Storm
- Fog

Unknown states fall back to "Cloudy".

---

# Visual Rules

Sunny
- Soft sunlight overlay
- Warm color balance

Cloudy
- Neutral lighting

Rain
- Thin rain particles
- Slightly darker roads

Snow
- Slow snow particles

Storm
- Rare lightning flash
- Optional thunder (disabled by default)

Fog
- Light depth haze
- Nearby markers remain fully visible

---

# Day / Night

Automatically calculated from device time.

Morning
06:00–10:00

Day
10:00–18:00

Sunset
18:00–20:00

Night
20:00–06:00

Transitions are animated over 500 ms.

---

# Seasons

Spring

Summer

Autumn

Winter

Season only adjusts color palette.

No gameplay changes.

---

# City Vitality Score

Displayed beside weather badge.

Calculated on backend using:

- Active events
- New memories
- Public activity
- Active businesses

Range

0–100

The client only displays the value.

---

# Rendering Order

Sky Overlay

↓

Weather Particles

↓

Google Map

↓

Markers

↓

Bottom Sheet

↓

Floating Buttons

Markers must always stay readable.

---

# Performance Budget

Weather particles

Maximum 80

Target FPS

60

Animation duration

200–500 ms

Disable expensive effects on low-end devices.

---

# Accessibility

Animations respect reduced-motion setting.

No flashing faster than accessibility guidelines.

---

# Repository

LivingCityRepository

Methods

getCurrentWeather()

getCityScore()

refresh()

---

# Riverpod

livingCityProvider

weatherProvider

cityScoreProvider

---

# Failure Strategy

Weather unavailable

↓

Use cached value

↓

If cache missing

↓

Display neutral state

Never block the map.

---

# Tests

Unit

Weather mapping

Season calculation

Day/Night calculation

Widget

Weather badge

City score card

Overlay renderer

Integration

Weather refresh

Location change

Animation transitions

---

# Acceptance Criteria

✓ Weather loads

✓ City score visible

✓ Animations smooth

✓ Map interaction unaffected

✓ Cache works

✓ Accessibility respected

---

# Antigravity Sprint Prompt

Implement Living City Engine exactly as specified.

Keep all weather effects lightweight.

Never interfere with map gestures.

Integrate Riverpod providers.

Cache weather locally.

Use smooth transitions.

Run flutter analyze.

Run flutter test.

Update DEVELOPMENT_REPORT.md with rendering performance and weather integration results.
