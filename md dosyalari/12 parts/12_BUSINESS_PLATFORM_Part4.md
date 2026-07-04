
# Lokasyon Engineering Handbook
# 12_BUSINESS_PLATFORM.md
## PART 4 — Security, Moderation & Operational Policies

Document:
  Name: 12_BUSINESS_PLATFORM
  Version: 1.0
  Part: 4
  Status: Approved

# 27. Business Security

Rules

- Only verified businesses may publish campaigns.
- Only owners may edit business profiles.
- Administrators may suspend businesses.
- Suspended businesses become read-only.

---

# 28. Moderation Flow

Report Submitted
↓
Queued
↓
Admin Review
↓
Decision
↓
Warn | Remove | Suspend | Reject

---

# 29. Campaign Validation

Validate

- Active subscription
- Valid date range
- Banner uploaded
- Description present
- Business verified

---

# 30. Analytics Permissions

Business owners:
- Read own analytics

Admins:
- Read all analytics

Users:
- No analytics access

---

# 31. Notification Events

- Application Approved
- Application Rejected
- Campaign Started
- Campaign Expired
- Subscription Changed

---

# 32. Repository Contracts

BusinessModerationRepository

Methods

approveBusiness()
rejectBusiness()
suspendBusiness()
restoreBusiness()
reviewReports()

---

# 33. Offline Strategy

Cache

- Business profile
- Campaign list
- Subscription

Queue

- Profile edits
- Campaign edits

---

# 34. Acceptance Criteria

✓ Moderation flow documented

✓ Security defined

✓ Notifications mapped

✓ Offline strategy completed

END OF PART 4
