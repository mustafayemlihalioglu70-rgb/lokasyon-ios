# Lokasyon Engineering Handbook
# 05_NAVIGATION.md

# Objective

Build a scalable navigation architecture that supports future growth while keeping the user experience simple.

Navigation must be centralized using GoRouter.

---

# Navigation Philosophy

The map is the center of the application.

The application must always open on Discover.

Every navigation decision should require the fewest possible taps.

---

# Root Navigation

Splash

↓

Authentication

↓

Onboarding

↓

Main Application

---

# Main Application Structure

ShellRoute

Bottom Navigation

1. Discover
2. Home
3. Create
4. Businesses

Top AppBar

Left:
Settings

Right:
Profile

The center Create action is persistent across all tabs.

---

# Route Tree

/

splash

/login

/register

/onboarding

/app

/app/discover

/app/home

/app/business

/profile

/settings

/event/:id

/memory/:id

/business/:id

---

# Navigation Rules

The default route after authentication is:

/app/discover

The default selected bottom tab is Discover.

The Discover page state must remain alive when switching tabs.

---

# Bottom Navigation

Each tab maintains its own navigation stack.

Switching tabs must not rebuild pages.

State restoration is mandatory.

---

# Create Button

Floating center action.

Opens modal bottom sheet.

Available actions:

Create Memory

Create Event

Create Story

Create Business Review

Dismiss without changing navigation state.

---

# Bottom Sheets

Reusable.

Rounded.

Scrollable.

Must support drag-to-dismiss.

Must preserve state during keyboard interaction.

---

# Dialog Rules

Use dialogs only for:

Delete confirmation

Permission explanation

Critical errors

Everything else uses bottom sheets.

---

# Deep Links

Supported:

memory/{id}

event/{id}

business/{id}

Unknown links redirect to Discover.

---

# Route Guards

Authentication

Profile completed

Email verified

Business verification (business routes)

---

# Riverpod Integration

Router refreshes automatically when authentication state changes.

Navigation decisions must not be handled inside UI widgets.

---

# Animations

Default duration

250ms

Transitions

Fade

Slide

Bottom sheet

Material motion

Avoid unnecessary animations.

---

# Error Navigation

404

Redirect to Discover.

Unauthorized

Redirect to Login.

Incomplete profile

Redirect to Onboarding.

---

# Acceptance Criteria

- Discover opens first
- Bottom navigation preserved
- Deep links work
- Route guards work
- Navigation survives app restart
- Router fully integrated with Riverpod

---

# Antigravity Prompt

Implement the complete navigation architecture.

Use GoRouter with ShellRoute.

Preserve navigation state.

Use Discover as the application's entry screen.

Implement all route guards.

Run flutter analyze.

Run flutter test.

Update DEVELOPMENT_REPORT.md before finishing.
