# Lokasyon Engineering Handbook
# 01_PRODUCT_VISION.md

# Product Vision

## Vision Statement

Lokasyon is a location-based social platform that enables people to meet in the real world, preserve memories at physical places and help local businesses reach nearby audiences.

The application is built around one core idea:

> Every place has a story.

The platform transforms cities into living digital memories.

---

# Mission

Create the first location-first social platform where maps are the starting point instead of the feed.

---

# Product Goals

Primary Goals

- Encourage real-world interaction.
- Preserve memories at real locations.
- Help users discover events nearby.
- Help local businesses promote themselves.
- Build a trustworthy location ecosystem.

Secondary Goals

- Fast performance.
- Clean user experience.
- Reliable moderation.
- High scalability.

---

# Target Users

## Primary

18–35 years old

People who:

- travel
- meet friends
- visit cafés
- attend events
- enjoy photography

---

## Business Users

Restaurants

Cafés

Museums

Gyms

Hotels

Shopping centers

Local organizers

---

# MVP Scope (Frozen)

Included

✔ Discover Map

✔ Living City Engine

✔ Social Feed

✔ Stories

✔ Memories

✔ Events

✔ Comments

✔ Likes

✔ Business Platform

✔ User Profiles

✔ Notifications

Not Included

✘ AI recommendations

✘ Messaging

✘ Marketplace

✘ Payments inside app

No additional modules may be introduced during v1.0 development.

---

# Core User Journey

1. User opens Lokasyon.

2. Discover Map appears immediately.

3. User sees:

- memories
- businesses
- events

4. User taps a location.

5. Bottom sheet opens.

6. User joins an event or views memories.

7. User visits location.

8. GPS verifies presence.

9. User creates a memory.

10. Memory becomes visible on the map.

---

# Navigation

Default Screen

Discover Map

Bottom Navigation

1 Discover

2 Home

3 Create

4 Businesses

Top Navigation

Left

Settings

Right

Profile

---

# Home Feed

Contains

Stories

Posts

Location

Images

Likes

Comments

Save

Share

Open on Map

---

# Discover

Google Maps is the application's center.

Marker Types

Memory

Event

Business

Sponsored Business

User Location

Every marker opens a bottom sheet.

---

# Living City

The map reflects the current environment.

Weather

Sunny

Rain

Snow

Storm

Fog

Day/Night

Season

City Vitality Score

Animations are subtle and must never reduce readability.

---

# Business Platform

Businesses can

Apply

Purchase packages

Create campaigns

Appear as sponsored pins

Manage business profile

View analytics

---

# Success Metrics

- Daily Active Users
- Memories Created
- Events Joined
- Business Registrations
- User Retention
- Crash Free Sessions > 99.5%

---

# Product Principles

- Map first
- Mobile first
- Real locations only
- Performance first
- Simple UI
- Production quality
- Modular architecture

---

# Sprint Roadmap

Sprint 1
Project Setup

Sprint 2
Firebase

Sprint 3
Authentication

Sprint 4
Navigation

Sprint 5
Discover Map

Sprint 6
Living City Engine

Sprint 7
Home Feed

Sprint 8
Memory System

Sprint 9
Event System

Sprint 10
Business Platform

Sprint 11
Profile

Sprint 12
Notifications

Sprint 13
Security

Sprint 14
Testing

Sprint 15
Production Optimization

Sprint 16
Release Candidate

Sprint 17
Store Release

---

# Antigravity Prompt

You are responsible for implementing Lokasyon exactly as described.

Read the Master Architecture before this document.

Do not introduce new features.

Do not redesign navigation.

Respect the frozen MVP scope.

Every implementation must follow Feature-First Architecture and compile successfully.

Run flutter analyze and flutter test before ending every sprint.
