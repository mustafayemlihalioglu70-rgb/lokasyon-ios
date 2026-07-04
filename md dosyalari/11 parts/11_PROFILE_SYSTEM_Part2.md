
# Lokasyon Engineering Handbook
# 11_PROFILE_SYSTEM.md
## PART 2 — Data Model, Domain & State Architecture

Document:
  Name: 11_PROFILE_SYSTEM
  Version: 1.0
  Part: 2
  Status: Approved

# 14. Domain Model

The Profile module is composed of the following core domain objects:

- UserProfile
- UserStatistics
- FollowRelation
- SavedCollection
- ProfilePreferences

The domain layer must remain independent of Flutter and Firebase.

---

# 15. Entity Definitions

## UserProfile

Required fields:

- uid
- username
- displayName
- bio
- avatarUrl
- city
- country
- joinedAt

## UserStatistics

- followerCount
- followingCount
- memoryCount
- eventCount
- postCount
- totalLikesReceived

Statistics are read-only from the client.

---

# 16. DTO Strategy

Separate DTOs from Entities.

Firestore JSON
        ↓
ProfileDto
        ↓
Mapper
        ↓
UserProfile Entity

Never expose DTO objects to the UI.

---

# 17. Firestore Field Specification

users/{uid}

uid                 string      required
username            string      required
displayName         string      required
bio                 string      optional
avatarUrl           string      optional
city                string      optional
country             string      optional
followersCount      number      required
followingCount      number      required
memoryCount         number      required
eventCount          number      required
postCount           number      required
joinedAt            timestamp   required
updatedAt           timestamp   required

---

# 18. Isar Cache Model

Cached object:

CachedProfile

Fields:

- uid
- displayName
- avatarUrl
- statistics
- updatedAt

Expiration policy:

15 minutes.

Manual refresh always bypasses cache.

---

# 19. Repository Responsibilities

ProfileRepository is responsible for:

- profile retrieval
- cache synchronization
- avatar upload orchestration
- follow/unfollow orchestration
- pagination coordination

The repository never renders UI.

---

# 20. Data Sources

Remote

ProfileRemoteDataSource

Responsibilities

- Firestore
- Firebase Storage

Local

ProfileLocalDataSource

Responsibilities

- Isar cache
- Offline retrieval

---

# 21. State Machine

Idle
 ↓
Loading
 ↓
Success
 ├── Refreshing
 ├── Updating
 └── Failure

Failures must preserve the previous successful state.

---

# 22. Riverpod Providers

profileProvider

profileStatisticsProvider

followersProvider

followingProvider

savedContentProvider

Each provider owns its own lifecycle.

---

# 23. Synchronization Strategy

App Open
 ↓
Load Cache
 ↓
Render
 ↓
Fetch Remote
 ↓
Compare updatedAt
 ↓
Replace Cache
 ↓
Refresh UI

---

# 24. Firestore Security Rules

Users may edit:

displayName
bio
avatarUrl
city

Users may NOT edit:

followersCount
followingCount
memoryCount
postCount
eventCount

Those values are server-managed.

---

# 25. Cost Optimization

- Cache profile aggressively.
- Paginate every list.
- Avoid nested Firestore reads.
- Keep profile document small.
- Aggregate counters server-side.

---

# 26. Acceptance Criteria

✓ Cache used on startup

✓ Remote sync succeeds

✓ Statistics immutable

✓ DTO mapping validated

✓ Repository independent

END OF PART 2
