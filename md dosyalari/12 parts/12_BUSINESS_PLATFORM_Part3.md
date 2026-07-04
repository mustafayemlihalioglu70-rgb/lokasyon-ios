
# Lokasyon Engineering Handbook
# 12_BUSINESS_PLATFORM.md
## PART 3 — Business Dashboard, Analytics & Campaign Management

Document:
  Name: 12_BUSINESS_PLATFORM
  Version: 1.0
  Part: 3
  Status: Approved

# 18. Business Dashboard

Dashboard Sections

- Overview
- Campaigns
- Events
- Reviews
- Analytics
- Subscription
- Settings

---

# 19. Dashboard Metrics

Display:

- Profile Views
- Map Views
- Sponsored Pin Views
- Campaign Clicks
- Campaign Saves
- Navigation Requests
- Event Participants
- Average Rating

---

# 20. Analytics Schema

business_analytics/{businessId}

Fields

businessId
date
profileViews
mapViews
campaignViews
campaignClicks
pinClicks
navigationRequests
favorites
createdAt

---

# 21. Campaign Lifecycle

Draft
↓
Scheduled
↓
Active
↓
Expired
↓
Archived

Only Active campaigns appear publicly.

---

# 22. Review Model

business_reviews/{reviewId}

reviewId
businessId
userId
rating
comment
createdAt
updatedAt

Users may edit only their own reviews.

---

# 23. Widget Hierarchy

BusinessDashboard

├── OverviewCard
├── AnalyticsCard
├── CampaignList
├── EventList
├── ReviewList
├── SubscriptionCard
└── SettingsSection

---

# 24. Performance Rules

Dashboard initial load:
< 2 seconds

Analytics loaded lazily.

Charts request only required periods.

Pagination mandatory for reviews.

---

# 25. Riverpod

dashboardProvider
analyticsProvider
campaignListProvider
reviewProvider
subscriptionProvider

---

# 26. Acceptance Criteria

✓ Dashboard loads

✓ Analytics visible

✓ Campaign lifecycle implemented

✓ Reviews displayed

✓ Pagination working

END OF PART 3
