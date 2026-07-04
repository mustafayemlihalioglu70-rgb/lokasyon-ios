
# Lokasyon Engineering Handbook
# 12_BUSINESS_PLATFORM.md
## PART 5 — Testing, Performance & Production Readiness

Document:
  Name: 12_BUSINESS_PLATFORM
  Version: 1.0
  Part: 5
  Status: Approved

# 35. Testing Strategy

Unit Tests

- BusinessRepository
- CampaignRepository
- AnalyticsRepository
- ModerationRepository

Widget Tests

- Dashboard
- Campaign Card
- Review Card
- Subscription Card
- Analytics Widgets

Integration Tests

- Business application
- Approval flow
- Campaign publish
- Sponsored pin visibility
- Analytics retrieval

---

# 36. Performance Budget

Dashboard open:
< 2 seconds

Campaign creation:
< 1 second

Analytics refresh:
< 2 seconds

Firestore reads:
<= 10 per dashboard load

---

# 37. Firestore Indexes

Required indexes

- verificationStatus + city
- category + city
- businessId + createdAt
- campaignId + status
- businessId + rating

---

# 38. Failure Recovery

Campaign upload fails
→ Retry queue

Analytics unavailable
→ Cached values

Business suspended
→ Read-only mode

Network unavailable
→ Offline cache

---

# 39. Logging

Track

- dashboard_open
- campaign_created
- campaign_updated
- review_received
- subscription_changed

Sensitive business data must never be logged.

---

# 40. Production Checklist

- Security Rules deployed
- Indexes deployed
- Analytics verified
- Crashlytics enabled
- Offline validation complete
- flutter analyze clean
- flutter test passing

---

# 41. Definition of Done

The Business Platform module is complete only if:

- Business verification works
- Campaign lifecycle works
- Sponsored pins work
- Analytics available
- Security validated
- Performance budget respected
- Documentation updated

---

# 42. Antigravity Implementation Prompt

Implement the Business Platform according to Parts 1–5.

Requirements

- Feature-First Architecture
- Repository Pattern
- Riverpod code generation
- Firestore transactions where required
- Offline-first cache
- Production-ready error handling

Validation

1. flutter pub get
2. dart run build_runner build --delete-conflicting-outputs
3. flutter analyze
4. flutter test

Generate

- DEVELOPMENT_REPORT.md
- TEST_REPORT.md
- PERFORMANCE_REPORT.md

END OF PART 5
