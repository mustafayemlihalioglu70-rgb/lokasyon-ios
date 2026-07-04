
# Lokasyon Engineering Handbook
# 11_PROFILE_SYSTEM.md
## PART 3 — UI Specification, Widget Contracts & Interaction Flow

Document:
  Name: 11_PROFILE_SYSTEM
  Version: 1.0
  Part: 3

# 27. UI Philosophy

The Profile screen must prioritize identity first and content second.

Users should understand:
- Who this person is
- What they have shared
- Where they have been

Scrolling should feel continuous without blocking network operations.

---

# 28. Widget Hierarchy

ProfileScreen
├── ProfileAppBar
├── ProfileHeader
│   ├── Avatar
│   ├── DisplayName
│   ├── Username
│   ├── City
│   ├── Bio
│   └── ActionButtons
├── StatisticsSection
├── TabBar
├── TabView
│   ├── PostsGrid
│   ├── MemoriesGrid
│   ├── EventsList
│   └── SavedGrid
└── LoadingOverlay

Every widget should have a single responsibility.

---

# 29. UI Contracts

ProfileHeader
Inputs:
- UserProfile

Outputs:
- EditPressed
- FollowPressed
- SharePressed

StatisticsSection
Inputs:
- UserStatistics

Outputs:
- FollowersTapped
- FollowingTapped

ContentGrid
Inputs:
- PaginatedContent

Outputs:
- ItemSelected

---

# 30. Interaction Flow

Open Profile
      ↓
Load Cache
      ↓
Render Header
      ↓
Load Statistics
      ↓
Load Active Tab
      ↓
Background Refresh
      ↓
UI Updates

The header must never disappear while refreshing.

---

# 31. Pagination Strategy

Page Size:
20

Trigger:
80% scroll threshold

Duplicate requests are prevented.

Existing content remains visible while loading the next page.

---

# 32. Error Recovery

Avatar upload fails
→ Retry dialog

Profile update fails
→ Restore previous values

Followers unavailable
→ Show cached count

Tab request fails
→ Retry only that tab

No failure should crash the entire Profile screen.

---

# 33. Mermaid Sequence Diagram

```mermaid
sequenceDiagram
User->>ProfileScreen: Open
ProfileScreen->>Repository: getProfile()
Repository->>LocalCache: Read
LocalCache-->>Repository: Cached Profile
Repository-->>ProfileScreen: Render
Repository->>Firestore: Refresh
Firestore-->>Repository: Latest Data
Repository-->>ProfileScreen: Update UI
```

---

# 34. Performance Targets

Profile open:
< 1 second (cached)

Remote sync:
< 2 seconds

Avatar upload:
Progress indicator required

Memory usage:
Avoid retaining inactive tab data.

---

# 35. Accessibility

- Minimum touch target: 48dp
- Dynamic text supported
- Screen reader labels required
- High contrast text over images

---

# 36. Acceptance Matrix

| Test | Expected Result |
|------|-----------------|
| Open own profile | Header + stats visible |
| Open another profile | Follow button shown |
| Switch tabs | State preserved |
| Offline launch | Cached profile visible |
| Refresh | New data replaces cache |
| Avatar update | Cache invalidated |

---

# 37. Antigravity Implementation Notes

Implement reusable widgets.

No business logic inside widgets.

Widgets communicate only through Riverpod providers.

Run:
- flutter analyze
- flutter test

Update DEVELOPMENT_REPORT.md with rendering timings and widget rebuild statistics.

END OF PART 3
