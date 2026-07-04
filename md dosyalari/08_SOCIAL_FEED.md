# Lokasyon Engineering Handbook
# 08_SOCIAL_FEED.md

# Objective

Build a location-first social feed inspired by modern social platforms while preserving Lokasyon's identity.

The feed complements the map. It never replaces it.

---

# Product Philosophy

Discover = "Where should I go?"

Feed = "What happened there?"

Every post must be connected to a real location.

---

# Screen Layout

Top AppBar

- Application logo
- Notification shortcut

Stories Section

↓

Feed

↓

Infinite Pagination

Bottom Navigation remains visible.

---

# Stories

Horizontal list.

Types:

- User Story
- Event Story
- Business Story

Story lifetime:
24 hours

Maximum media:
10 items

---

# Feed Card

Header

- Avatar
- Username
- Time
- Location

Content

- Images (1-10)
- Caption

Actions

- Like
- Comment
- Save
- Share
- Open on Map

Footer

- Like count
- Comment count

---

# Firestore Collections

posts/

post_images/

stories/

story_views/

post_likes/

comments/

saved_posts/

---

# Post Schema

postId
authorId
locationId
latitude
longitude
caption
imageCount
likeCount
commentCount
visibility
createdAt
updatedAt

---

# Feed Rules

Newest first.

Pagination:
20 posts per request.

Only load visible images.

Images cached locally.

---

# Comments

Nested replies supported.

Maximum depth:
2

Sort:

Newest

Most liked

Author can delete own comments.

---

# Likes

One like per user.

Optimistic UI update.

Rollback if request fails.

---

# Save

Saved posts stored under user document.

Offline supported.

---

# Open on Map

Every post contains exact coordinates.

Selecting "Open on Map"

↓

Switch to Discover

↓

Focus camera

↓

Open related marker

---

# Repository

FeedRepository

Methods

getFeed()

likePost()

comment()

save()

stories()

---

# Riverpod Providers

feedProvider

storiesProvider

commentProvider

likeProvider

savedPostsProvider

---

# Performance

Pagination mandatory.

Lazy image loading.

CachedNetworkImage required.

No blocking queries.

---

# Offline

Show cached feed.

Queue likes/comments until online.

Synchronize automatically.

---

# Security

Only owner edits own post.

Comments require authentication.

Stories expire automatically.

---

# Acceptance Tests

✓ Stories visible

✓ Feed paginated

✓ Like works

✓ Comment works

✓ Save works

✓ Open on map works

✓ Offline cache works

---

# Antigravity Sprint Prompt

Implement the Social Feed module exactly as specified.

Keep Discover and Feed independent modules.

Use Firestore pagination.

Use CachedNetworkImage.

Implement optimistic updates.

Support offline synchronization.

Run flutter analyze.

Run flutter test.

Generate DEVELOPMENT_REPORT.md including feed performance metrics.
