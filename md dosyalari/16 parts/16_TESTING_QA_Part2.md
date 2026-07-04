
# Lokasyon Engineering Handbook
# 16_TESTING_QA.md
## PART 2 — Unit, Widget & Integration Testing Specifications

Document:
  Name: 16_TESTING_QA
  Version: 1.0
  Part: 2
  Status: Approved

# 9. Unit Testing Standards

Every Domain Service

- deterministic
- isolated
- dependency injected

Repository tests must mock:

- Firestore
- Firebase Auth
- Storage
- Cloud Functions

---

# 10. Widget Testing

Required Widgets

- Discover Map
- Feed Card
- Memory Card
- Event Card
- Profile Header
- Business Card
- Notification Card

Every widget must support loading, success and error states.

---

# 11. Integration Testing

Critical Flows

- Authentication
- Memory Creation
- Event Join
- Follow User
- Business Application
- Campaign Publish
- Notification Delivery

Each flow must validate both UI and backend synchronization.

---

# 12. Test Data Strategy

Use dedicated test fixtures.

Never reuse production data.

Generate deterministic UUIDs where required.

---

# 13. Mocking Policy

Allowed

- Mock Repositories
- Mock Firebase
- Fake HTTP responses

Not Allowed

- Live Firestore
- Production Storage
- Production Authentication

---

# 14. CI Validation

Every Pull Request executes:

- flutter analyze
- flutter test
- dart format
- build_runner validation

Merge is blocked if any step fails.

---

# 15. Acceptance Criteria

✓ Widget testing documented

✓ Integration testing documented

✓ CI validation approved

END OF PART 2
