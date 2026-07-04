
# Lokasyon Engineering Handbook
# 13_NOTIFICATION_SYSTEM.md
## PART 2 — Data Model, Preferences & Delivery Pipeline

Document:
  Name: 13_NOTIFICATION_SYSTEM
  Version: 1.0
  Part: 2
  Status: Approved

# 9. Notification Preferences

Users can independently enable or disable:

- Likes
- Comments
- Follows
- Memories
- Events
- Business
- System

Critical system notifications cannot be disabled.

---

# 10. Preference Schema

notification_preferences/{uid}

uid
likes
comments
follows
memories
events
business
system
updatedAt

---

# 11. FCM Token Model

notification_tokens/{tokenId}

tokenId
uid
platform
deviceName
appVersion
createdAt
lastSeenAt

Multiple devices per user are supported.

---

# 12. Delivery Pipeline

Event Trigger
↓
Cloud Function
↓
Preference Check
↓
Build Notification
↓
Save Firestore
↓
Send FCM
↓
Delivery Result Logged

---

# 13. Repository Contract

NotificationRepository

Required methods

getNotifications()

markAsRead()

markAllAsRead()

deleteNotification()

updatePreferences()

registerDevice()

---

# 14. Riverpod Providers

notificationProvider

notificationPreferenceProvider

deviceTokenProvider

unreadCountProvider

---

# 15. Delivery Rules

Maximum retry count:
3

Retry strategy:
Exponential Backoff

Expired notifications are discarded.

---

# 16. Acceptance Criteria

✓ Preferences documented

✓ Delivery pipeline finalized

✓ Repository contract approved

END OF PART 2
