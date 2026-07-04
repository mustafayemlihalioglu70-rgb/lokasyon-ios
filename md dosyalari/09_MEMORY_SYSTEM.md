# Lokasyon Engineering Handbook
# 09_MEMORY_SYSTEM.md

# Objective

The Memory System is the signature feature of Lokasyon.

Unlike a normal social post, a Memory is permanently attached to a real geographic location after GPS verification.

A memory becomes part of that place's digital history.

---

# Product Principles

A memory:

- belongs to one real location
- has one owner
- may contain multiple media files
- can receive likes and comments
- is discoverable from both Map and Feed

A user must be physically present to create a memory.

---

# User Flow

```text
Discover Map
      │
      ▼
Tap Create
      │
      ▼
Create Memory
      │
      ▼
GPS Verification
      │
      ├── Failed → Explain & Retry
      └── Success
              │
              ▼
Select Photos
              │
              ▼
Compress Images
              │
              ▼
Upload Queue
              │
              ▼
Firestore + Storage
              │
              ▼
Create Marker
```

---

# GPS Verification Rules

Requirements:

- Location permission granted
- Accuracy ≤ 30 meters
- Mock location detection (when available)
- Timestamp within current session

If verification fails:

- User may retry
- No memory document is created

---

# Firestore Collections

memories/
memory_comments/
memory_likes/
memory_reports/

---

# Memory Document

```yaml
memoryId: string
ownerId: string
title: string
description: string
latitude: double
longitude: double
city: string
country: string
mediaCount: int
visibility: public
likeCount: int
commentCount: int
createdAt: timestamp
updatedAt: timestamp
```

---

# Firebase Storage

memories/

{uid}/

{memoryId}/

image_001.jpg

image_002.jpg

thumbnail.jpg

---

# Image Pipeline

1. Pick image(s)
2. Remove EXIF metadata
3. Compress
4. Generate thumbnail
5. Upload
6. Update Firestore

Original files are never shown in feed.

---

# Offline Strategy

If offline:

- Queue upload locally
- Preserve metadata
- Retry automatically

Upload queue survives app restart.

---

# Repository Contract

MemoryRepository

Methods:

createMemory()

deleteMemory()

getNearbyMemories()

getMemory()

toggleLike()

comment()

report()

---

# Riverpod

memoryCreationProvider

memoryListProvider

memoryDetailProvider

memoryCommentProvider

memoryLikeProvider

---

# Widget Hierarchy

CreateMemoryScreen

 ├─ LocationStatusCard
 ├─ ImagePickerGrid
 ├─ DescriptionField
 ├─ UploadProgress
 └─ PublishButton

MemoryDetailScreen

 ├─ Gallery
 ├─ Metadata
 ├─ LikeBar
 ├─ Comments
 └─ MapPreview

---

# Security Rules

Only owner can edit/delete.

Anyone can read public memories.

Comments require authentication.

Reports are immutable.

---

# Edge Cases

- GPS disabled
- Upload interrupted
- Duplicate taps
- Network lost during upload
- Storage upload succeeds but Firestore fails
- Firestore succeeds but thumbnail fails

Every failure must leave the system recoverable.

---

# Acceptance Tests

✓ GPS verification required
✓ Memory uploads
✓ Marker appears
✓ Images compressed
✓ Offline queue works
✓ Likes/comments work
✓ Open from map works
✓ Open from feed works

---

# Antigravity Sprint Prompt

Implement the complete Memory System.

Requirements:

- GPS verification before creation.
- Firebase Storage upload pipeline.
- EXIF removal.
- Image compression.
- Thumbnail generation.
- Offline upload queue.
- Repository pattern.
- Riverpod AsyncNotifier.
- Firestore + Storage synchronization.

Do not bypass repository architecture.

Run:
- flutter analyze
- flutter test

Generate DEVELOPMENT_REPORT.md including upload timings, cache behavior and failure recovery results.
