
# Lokasyon Engineering Handbook
# 11_PROFILE_SYSTEM.md
## PART 1 — Product Requirements & Architecture Foundation

> Version: 1.0
> Status: Approved
> Module Owner: Profile Team

# 1. Executive Summary

The Profile System is the identity hub of the Lokasyon platform.

Unlike a traditional profile page, this module aggregates every user-owned asset:
- Personal information
- Posts
- Memories
- Events
- Saved content
- Social relationships
- Statistics

The profile module must remain highly responsive even for users with thousands of memories and posts.

---

# 2. Scope

Included

- Public profile
- Private profile
- Edit profile
- Avatar management
- Follow / Unfollow
- Followers list
- Following list
- Posts tab
- Memories tab
- Events tab
- Saved tab
- Statistics

Excluded (v1.0)

- Messaging
- Blocking users
- Close friends
- Verified badge requests

---

# 3. Product Goals

Primary goals

1. Make identity simple.
2. Make content discoverable.
3. Keep navigation intuitive.
4. Support future scalability.

Non-functional goals

- First meaningful paint < 1.5s
- Smooth scrolling (60 FPS target)
- Offline cache for profile header
- Cached avatar loading

---

# 4. User Stories

## Visitor

As a visitor I want to open another user's profile so I can discover their memories and events.

Acceptance:
- Public information loads.
- Public memories appear.
- Follow button visible.

## Owner

As the owner I want to edit my profile.

Acceptance:
- Changes persist.
- Avatar updates.
- Cache refreshes automatically.

---

# 5. Information Architecture

Profile
├── Header
├── Statistics
├── Bio
├── Action Buttons
├── Tabs
│   ├── Posts
│   ├── Memories
│   ├── Events
│   └── Saved
└── Infinite Content Area

---

# 6. Screen Specification

Header
- Avatar
- Display name
- Username
- City
- Bio

Statistics
- Followers
- Following
- Memories
- Events
- Posts

Actions
- Edit Profile (owner)
- Follow (visitor)
- Share Profile

---

# 7. Firestore Model

Collection:
users/

Document

uid
displayName
username
bio
avatarUrl
city
country
followersCount
followingCount
memoryCount
eventCount
postCount
joinedAt
updatedAt

Counter fields are maintained server-side.

---

# 8. Navigation Flow

Login
  ↓
Discover
  ↓
Profile
  ↓
Posts | Memories | Events | Saved

Navigation back must restore previous scroll position.

---

# 9. Architecture Decision Record (ADR-001)

Decision:
Profile statistics are stored as aggregate counters.

Reason:
Counting child collections on every profile load is expensive.

Consequence:
Counters must be updated transactionally whenever related data changes.

---

# 10. Repository Contract

ProfileRepository

Required operations:

- getProfile()
- updateProfile()
- uploadAvatar()
- followUser()
- unfollowUser()
- getFollowers()
- getFollowing()
- getPosts()
- getMemories()
- getEvents()
- getSaved()

Repository implementations must never expose Firebase objects to UI.

---

# 11. Riverpod State Flow

UI
 ↓
ProfileNotifier
 ↓
ProfileRepository
 ↓
ProfileRemoteDataSource
 ↓
Cloud Firestore

Errors travel back through AsyncValue.

---

# 12. Performance Budget

Profile Header
< 250 ms from cache

Avatar
CachedNetworkImage

Lists
20 items/page

Images
Lazy loaded

No synchronous work on UI thread.

---

# 13. Acceptance Criteria

- Profile opens successfully.
- Statistics displayed.
- Tabs preserve state.
- Avatar cached.
- Scroll position restored.
- Offline header available.

END OF PART 1
