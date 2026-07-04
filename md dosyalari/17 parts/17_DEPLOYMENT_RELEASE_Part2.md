
# Lokasyon Engineering Handbook
# 17_DEPLOYMENT_RELEASE.md
## PART 2 — CI/CD, Build Automation & Artifact Management

Document:
  Name: 17_DEPLOYMENT_RELEASE
  Version: 1.0
  Part: 2
  Status: Approved

# 9. Continuous Integration

Every Pull Request executes:

- flutter pub get
- dart format --set-exit-if-changed .
- dart analyze
- dart run build_runner build --delete-conflicting-outputs
- flutter test

Any failure blocks merging.

---

# 10. Continuous Delivery

Successful builds are deployed automatically to:

Development
↓

QA
↓

Staging

Production deployment always requires manual approval.

---

# 11. Build Artifacts

Generate

- Android APK
- Android App Bundle (AAB)
- Symbol files
- Obfuscation mapping
- Release notes

Artifacts are versioned and retained.

---

# 12. Environment Variables

Separate configuration per environment.

Required

- Firebase Project ID
- API Keys
- App Check Keys
- Crashlytics
- Analytics

Secrets are never committed to Git.

---

# 13. Rollback Strategy

Production Release
↓

Health Check

↓

Failure?

├── No → Complete
└── Yes
      ↓
Rollback Previous Version
      ↓
Incident Report

Rollback must preserve database integrity.

---

# 14. Repository Requirements

ReleaseRepository

Methods

createRelease()
publishBuild()
rollbackRelease()
generateReleaseNotes()

---

# 15. Acceptance Criteria

✓ CI pipeline documented

✓ CD workflow documented

✓ Rollback strategy approved

END OF PART 2
