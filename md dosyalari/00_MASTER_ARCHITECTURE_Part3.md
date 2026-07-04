# Lokasyon Engineering Handbook
## 00_MASTER_ARCHITECTURE.md (Part 3)

# Security Architecture

## Authentication

- Firebase Authentication is the only authentication provider.
- Every request requiring user identity must use the authenticated UID.
- Anonymous users may browse public content but cannot create memories, events or comments.

## Authorization

Role model:

- user
- verified_business
- admin

Permissions are enforced by Firestore Security Rules, never by the UI alone.

---

# Trust & Safety

The application must protect the integrity of location-based content.

Rules:

- Memories require GPS verification.
- Events require a valid location.
- Rate-limit memory and comment creation.
- Report system for posts, memories, events and businesses.
- Soft delete before permanent deletion.
- Audit logs for moderation actions.

---

# Offline-First Strategy

Source of truth:

Cloud Firestore

Local cache:

Isar

Workflow:

1. Read cached data.
2. Render UI immediately.
3. Fetch latest data.
4. Merge differences.
5. Update cache.
6. Refresh UI.

Conflicts use server timestamp.

---

# Dependency Injection

Riverpod is the only dependency injection mechanism.

No global singletons except Firebase initialization.

Repositories are injected through Providers.

---

# Logging

Development

- Talker
- Structured logs
- Request timing

Production

- Crashlytics
- Firebase Performance
- Minimal logging

Sensitive information must never be logged.

---

# Testing Strategy

Unit Tests

- Repository
- Services
- Use Cases

Widget Tests

- Buttons
- Cards
- Feed
- Bottom Sheets
- Map Widgets

Integration Tests

- Authentication
- Memory creation
- Event creation
- Business onboarding
- Comment flow

Golden Tests

- Critical reusable widgets only.

---

# Performance Budget

Cold start target:
< 2 seconds

Feed opening:
< 1 second

Map interaction:
60 FPS target

Image loading:
Cached whenever possible.

Firestore reads should always be paginated.

---

# Definition of Done

A sprint is complete only if:

- flutter analyze passes
- flutter test passes
- integration tests pass
- no TODO remains
- no placeholder implementation remains
- documentation updated
- architecture respected

---

# Git Workflow

Main

Production only.

Develop

Stable integration.

Feature branches

feature/<module-name>

Every merge requires review.

---

# Antigravity Master Rules

You are the lead Flutter engineer of the Lokasyon project.

Before implementing anything:

1. Read every previous engineering document.
2. Never violate architecture rules.
3. Never bypass repositories.
4. Never access Firebase directly from UI.
5. Keep modules independent.
6. Keep code production-ready.
7. Do not invent new features.
8. Respect the frozen v1.0 scope.
9. Run flutter analyze.
10. Run flutter test.
11. Fix every issue before finishing.
12. Update DEVELOPMENT_REPORT.md after every sprint.

# Sprint 0 Completion

When this document is accepted, Sprint 0 is officially complete.

The project may proceed to:

01_PRODUCT_VISION.md
