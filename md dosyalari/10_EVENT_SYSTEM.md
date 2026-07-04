# Lokasyon Engineering Handbook
# 10_EVENT_SYSTEM.md

# Objective

The Event System enables users to organize and join real-world activities.

Events are location-first and tightly integrated with Discover Map.

---

# Product Principles

Every event:

- has one organizer
- belongs to one location
- has one start time
- has one end time
- may have a participant limit
- appears on the Discover Map

Events can be:

- Public
- Private (invite only)

---

# User Journey

```text
Tap Create
      │
      ▼
Create Event
      │
      ▼
Choose Location
      │
      ▼
GPS Verification
      │
      ▼
Add Details
      │
      ▼
Publish
      │
      ▼
Event Marker Appears
```

---

# Event Schema

```yaml
eventId: string
hostId: string
title: string
description: string
latitude: double
longitude: double
city: string
startAt: timestamp
endAt: timestamp
visibility: public|private
capacity: int
participantCount: int
status: active|ended|cancelled
createdAt: timestamp
updatedAt: timestamp
```

---

# Collections

events/
event_participants/
event_comments/
event_reports/

---

# Join Flow

User taps event

↓

Details Bottom Sheet

↓

Join

↓

Capacity Check

↓

Already Joined?

↓

Add Participant

↓

Send Notification

---

# Event Rules

Organizer may:

- Edit
- Cancel
- Close registrations

Participants may:

- Join
- Leave
- Comment
- Share

Past events become read-only.

---

# Repository

EventRepository

Methods

createEvent()

updateEvent()

joinEvent()

leaveEvent()

cancelEvent()

getNearbyEvents()

---

# Riverpod

eventListProvider

eventDetailProvider

eventCreationProvider

participantProvider

---

# Widget Tree

EventDetailScreen

 ├─ Header
 ├─ MapPreview
 ├─ Information
 ├─ Participants
 ├─ Comments
 └─ JoinButton

CreateEventScreen

 ├─ Title
 ├─ Description
 ├─ DateTime
 ├─ Capacity
 ├─ LocationPicker
 └─ Publish

---

# Firestore Rules

Only organizer edits event.

Only authenticated users join.

Participant count updated transactionally.

---

# Offline

Queued event creation.

Join/leave retries automatically.

---

# Edge Cases

- Capacity reached
- Host deletes event
- User joins twice
- GPS unavailable
- Event expired
- Network interruption

---

# Acceptance Criteria

✓ Event creation works

✓ GPS verified

✓ Join/Leave works

✓ Capacity enforced

✓ Marker visible

✓ Event opens from map

✓ Notifications triggered

---

# Antigravity Sprint Prompt

Implement the complete Event System.

Use transactions for participant updates.

Verify GPS before creation.

Display events as map markers.

Use Feature-First architecture.

Run flutter analyze.

Run flutter test.

Update DEVELOPMENT_REPORT.md with event lifecycle, transaction behavior and performance measurements.
