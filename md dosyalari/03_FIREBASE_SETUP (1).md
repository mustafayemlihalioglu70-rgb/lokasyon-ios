# Lokasyon Engineering Handbook
# 03_FIREBASE_SETUP.md

# Objective

Configure Firebase as the single backend platform for Lokasyon.

This sprint establishes a production-ready Firebase foundation. No UI development is performed.

---

# Firebase Services

Required:

- Firebase Core
- Authentication
- Cloud Firestore
- Firebase Storage
- Cloud Functions
- Firebase Messaging
- Firebase Analytics
- Crashlytics
- Performance Monitoring

---

# Project Environments

Two Firebase projects are mandatory.

Development

- lokasyon-dev

Production

- lokasyon-prod

Development and production data must never mix.

---

# Firestore Collections

users/
posts/
stories/
memories/
events/
businesses/
business_packages/
comments/
likes/
notifications/
reports/

Each collection must have:

- createdAt (server timestamp)
- updatedAt (server timestamp)
- createdBy (uid)

---

# Suggested Document IDs

Use Firestore auto-generated IDs.

Never use usernames as document IDs.

---

# Storage Structure

storage/

users/
  avatars/

posts/
  images/

stories/

memories/
  images/

businesses/
  logos/
  campaigns/

Each uploaded filename:

<uid>_<timestamp>_<uuid>

---

# Security Principles

Authentication required for write operations.

Public:

- Read public memories
- Read public events
- Read public businesses

Authenticated:

- Create memories
- Create posts
- Join events
- Comment
- Like

Business role:

- Edit own business
- Create campaigns

Admin:

- Moderate reports
- Remove content

Authorization must be enforced with Firestore Security Rules.

---

# Firestore Index Policy

Indexes are required for:

- location + createdAt
- eventDate + city
- businessCategory + city
- userId + createdAt
- postId + createdAt

Avoid unindexed compound queries.

---

# Notifications

Firebase Cloud Messaging is the only push provider.

Notification types:

- Memory liked
- Comment received
- Event reminder
- Business approval
- Campaign published

---

# Analytics Events

Track only meaningful events.

Examples:

app_open

memory_created

event_joined

business_registered

story_created

post_liked

Do not log personal content.

---

# Crash Reporting

Crashlytics enabled only outside debug mode.

Every fatal exception must be reported.

Sensitive information must never be attached.

---

# App Check

Enable Firebase App Check before production release.

Support:

Android

iOS

Reject requests without valid App Check token when production is enabled.

---

# Backup Strategy

Firestore scheduled exports.

Storage lifecycle rules for orphaned uploads.

Keep backups independent from production.

---

# Acceptance Criteria

[ ] Firebase connected
[ ] Firestore enabled
[ ] Storage enabled
[ ] Messaging configured
[ ] Analytics configured
[ ] Crashlytics configured
[ ] Performance Monitoring enabled
[ ] Security rules drafted
[ ] Collections documented

---

# Antigravity Prompt

Implement Firebase infrastructure only.

Configure every Firebase service listed in this document.

Do not implement feature logic.

Generate Firestore collections.

Configure Storage.

Configure Analytics.

Configure Crashlytics.

Configure Messaging.

Document every configuration in DEVELOPMENT_REPORT.md.

Run flutter analyze and flutter test before finishing.
