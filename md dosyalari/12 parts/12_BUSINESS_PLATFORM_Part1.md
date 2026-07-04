
# Lokasyon Engineering Handbook
# 12_BUSINESS_PLATFORM.md
## PART 1 — Product Vision & Business Architecture

Document:
  Name: 12_BUSINESS_PLATFORM
  Version: 1.0
  Part: 1
  Status: Approved

# 1. Executive Summary

The Business Platform allows verified local businesses to establish an official presence inside Lokasyon.

Businesses are not ordinary users.

They gain access to business-specific tools such as:

- Official business profile
- Sponsored map pins
- Campaign publishing
- Event organization
- Analytics dashboard

Business accounts must always be verified before gaining promotional privileges.

---

# 2. Objectives

Primary goals

- Help nearby users discover businesses.
- Increase real-world visits.
- Create a sustainable revenue model.
- Preserve trust by verifying businesses.

---

# 3. User Journey

Business
    ↓
Open Business Tab
    ↓
Learn About Platform
    ↓
Submit Application
    ↓
Verification Review
    ↓
Approved
    ↓
Business Dashboard
    ↓
Create Campaign / Event / Sponsored Pin

---

# 4. Business Roles

Pending Business

- Application submitted
- No promotion features

Verified Business

- Business profile
- Campaigns
- Sponsored pins
- Analytics

Administrator

- Review applications
- Approve / Reject
- Suspend business account

---

# 5. Business Profile

Required fields

- Business Name
- Category
- Description
- Logo
- Cover Image
- Address
- City
- Coordinates
- Phone
- Website (optional)
- Opening Hours

---

# 6. Firestore Collections

businesses/

business_applications/

business_campaigns/

business_events/

business_reviews/

business_analytics/

---

# 7. Architecture Principles

Presentation
    ↓
BusinessNotifier
    ↓
BusinessRepository
    ↓
RemoteDataSource
    ↓
Firestore

Business logic must remain outside widgets.

---

# 8. Acceptance Criteria

- Business application flow defined
- Roles documented
- Firestore collections identified
- Architecture approved

END OF PART 1
