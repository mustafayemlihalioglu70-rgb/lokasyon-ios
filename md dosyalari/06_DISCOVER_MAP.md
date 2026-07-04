# Lokasyon Engineering Handbook
# 06_DISCOVER_MAP.md

# Objective

Implement the core experience of Lokasyon.

The Discover Map is the application's home screen and the center of every user journey.

No other module has higher priority.

---

# User Experience Goals

When the application opens:

1. Splash
2. Authentication Check
3. Discover Map

The map must become interactive in under 2 seconds on a normal network.

---

# Discover Layout

Top Area

- Search Bar
- Filter Button
- Current Weather Badge
- City Vitality Score

Center

Google Map

Bottom

Expandable Bottom Sheet

Floating Actions

- Current Location
- Recenter Map

---

# Map Camera

Initial camera:

Current GPS

Fallback:

Selected city

Camera animation:

300ms ease

Never jump instantly.

---

# Marker Types

Memory Pin

- Purple

Event Pin

- Green

Business Pin

- Mint

Sponsored Business

- Gold

Current User

- Blue

Selected Marker

- Enlarged animation

---

# Marker Behaviour

Tap

↓

Animate Marker

↓

Open Bottom Sheet

↓

Load Detail

↓

Allow Actions

No navigation occurs.

---

# Bottom Sheet

Sections

Header

Image

Location

Description

Action Buttons

Actions

Open

Navigate

Comments

Share

Save

Close

Supports drag.

---

# Filters

Users can filter by

- Memories
- Events
- Businesses
- Sponsored
- Today
- Nearby

Multiple filters may be active.

---

# Search

Search supports

City

Business

Memory title

Event title

Search always keeps the map visible.

---

# Firestore Query Strategy

Load only data inside visible map bounds.

When camera changes:

1. Calculate viewport
2. Request matching documents
3. Merge into cache
4. Update markers

Never load the entire database.

---

# Caching

Memory markers

Event markers

Business markers

cached locally with Isar.

Cache expires after configurable duration.

---

# Performance Rules

Marker clustering required.

Maximum simultaneous visible markers:
500

Image thumbnails only on map.

Full images loaded after marker selection.

Avoid rebuilding GoogleMap widget.

---

# Living City Integration

The Discover page hosts Living City Engine.

Weather animation layer

↓

Season layer

↓

Map

↓

Markers

↓

Bottom Sheet

Weather must never block interaction.

---

# Repository

DiscoverRepository

Methods

getVisibleMarkers()

search()

getMarkerDetail()

refreshViewport()

---

# Riverpod

Providers

currentLocationProvider

discoverMapProvider

markerProvider

filterProvider

searchProvider

selectedMarkerProvider

---

# Widget Tree

DiscoverScreen

 ├─ SearchBar

 ├─ WeatherBadge

 ├─ CityScoreCard

 ├─ GoogleMapWidget

 ├─ FloatingButtons

 └─ MarkerBottomSheet

---

# Error Handling

Location denied

↓

Show explanation

↓

Continue without GPS

No internet

↓

Show cached markers

Firestore unavailable

↓

Retry silently

---

# Testing

Unit

Viewport calculation

Repository

Marker mapping

Widget

Map controls

Bottom sheet

Filters

Integration

Open app

Move map

Load markers

Open memory

Apply filters

---

# Acceptance Criteria

✓ Discover is default screen

✓ Google Maps loads

✓ Marker clustering works

✓ Filters work

✓ Search works

✓ Bottom sheet works

✓ Living City overlay attached

✓ Offline cache works

✓ 60 FPS target maintained

---

# Antigravity Sprint Prompt

Implement the complete Discover module.

Requirements:

- Use google_maps_flutter.
- Load markers only inside the visible viewport.
- Implement marker clustering.
- Integrate Riverpod providers.
- Implement repository pattern.
- Integrate Isar cache.
- Connect Living City layer without affecting map interaction.
- Do not implement Memories or Events logic beyond displaying markers.
- Run flutter analyze.
- Run flutter test.
- Fix every warning.
- Generate DEVELOPMENT_REPORT.md summarizing architecture decisions and performance results.
