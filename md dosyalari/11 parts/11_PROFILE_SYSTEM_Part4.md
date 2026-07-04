
# Lokasyon Engineering Handbook
# 11_PROFILE_SYSTEM.md
## PART 4 — Backend Contracts, Security & Offline Strategy

Document:
  Name: 11_PROFILE_SYSTEM
  Version: 1.0
  Part: 4

# 38. Backend Architecture

The Profile module communicates with Firebase only through repository implementations.

Presentation
    ↓
Application
    ↓
Repository
    ↓
Remote Data Source
    ↓
Cloud Firestore / Firebase Storage

No widget may import Firebase packages directly.

---

# 39. Firestore Collections

users/{uid}

followers/{uid}/items

following/{uid}/items

saved_posts/{uid}/items

saved_memories/{uid}/items

profile_reports/

audit_logs/

---

# 40. Follow Transaction

User presses Follow

↓

Cloud Function / Firestore Transaction

↓

Create follower record

↓

Create following record

↓

Increment counters

↓

Create notification

↓

Return success

The operation must be atomic.

---

# 41. Avatar Upload Pipeline

Choose image

↓

Validate format

↓

Strip EXIF metadata

↓

Compress image

↓

Generate thumbnail

↓

Upload thumbnail

↓

Upload original

↓

Update Firestore

↓

Invalidate cache

---

# 42. Offline Behaviour

Cached elements

- Header
- Statistics
- Last opened tab
- Avatar
- Saved posts
- Saved memories

Queued actions

- Follow
- Unfollow
- Profile update

Conflicts resolved using latest server timestamp.

---

# 43. Security Requirements

Users may update only:

- displayName
- bio
- city
- avatarUrl

Protected fields:

- role
- counters
- uid
- joinedAt

Requests violating these rules must be rejected.

---

# 44. Abuse Prevention

Rate limits

Profile updates:
10/hour

Avatar updates:
5/day

Follow requests:
120/hour

Repeated failures are logged.

---

# 45. Monitoring

Track:

profile_open

profile_updated

avatar_uploaded

follow_started

follow_completed

Events must never contain personal content.

---

# 46. Acceptance Matrix

✓ Follow transaction is atomic

✓ Cache refreshes after avatar upload

✓ Offline updates synchronize

✓ Security rules reject invalid writes

✓ Counters remain consistent

---

# 47. Antigravity Sprint Notes

Implement backend exactly as specified.

Use Firestore transactions.

Prefer Cloud Functions for aggregate updates.

Keep repositories independent.

Generate DEVELOPMENT_REPORT.md including:

- cache hit ratio
- Firestore reads
- upload duration
- synchronization results

END OF PART 4
