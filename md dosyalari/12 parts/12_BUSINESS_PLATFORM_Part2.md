
# Lokasyon Engineering Handbook
# 12_BUSINESS_PLATFORM.md
## PART 2 — Data Model, Verification & Subscription Architecture

Document:
  Name: 12_BUSINESS_PLATFORM
  Version: 1.0
  Part: 2
  Status: Approved

# 9. Business Verification Flow

Business Application
        ↓
Automatic Validation
        ↓
Manual Review
        ↓
Approved / Rejected
        ↓
Notification
        ↓
Business Dashboard Enabled

Applications remain read-only while under review.

---

# 10. Business Firestore Schema

Collection

businesses/{businessId}

Fields

businessId          string
ownerUid            string
name                string
category            string
description         string
logoUrl             string
coverUrl            string
address             string
city                string
latitude            double
longitude           double
phone               string
website             string?
openingHours        map
verificationStatus  pending|approved|rejected
subscriptionPlan    free|starter|pro
createdAt           timestamp
updatedAt           timestamp

---

# 11. Campaign Schema

business_campaigns/{campaignId}

campaignId
businessId
title
description
bannerUrl
startsAt
endsAt
isSponsored
status
createdAt

Campaigns outside their active dates must never be displayed.

---

# 12. Sponsored Pin Model

Each sponsored pin contains:

- businessId
- campaignId
- latitude
- longitude
- priority
- expiresAt

Sponsored pins are visually distinct but must never hide normal user content.

---

# 13. Repository Contract

BusinessRepository

Required operations

- submitApplication()
- getBusinessProfile()
- updateBusinessProfile()
- createCampaign()
- getCampaigns()
- getAnalytics()
- cancelCampaign()

Repositories return domain entities only.

---

# 14. Riverpod Providers

businessProfileProvider

businessApplicationProvider

campaignProvider

analyticsProvider

subscriptionProvider

Each provider owns an independent loading state.

---

# 15. Subscription Plans (v1.0)

Free

- Business profile
- Limited visibility

Starter

- Campaign publishing
- Basic analytics

Pro

- Sponsored pins
- Extended analytics
- Priority visibility

Payment implementation is outside v1.0 scope.
Only plan architecture is defined.

---

# 16. Security Principles

Only verified businesses may:

- publish campaigns
- create sponsored pins

Only business owners may edit their own profile.

Administrators may:

- approve
- reject
- suspend

---

# 17. Acceptance Criteria

✓ Business schema finalized

✓ Verification flow documented

✓ Subscription architecture defined

✓ Repository contracts approved

END OF PART 2
