# Lokasyon Engineering Handbook
# 04_AUTH_SYSTEM.md

# Objective

Implement a secure, scalable authentication and onboarding system.

## Supported Authentication

- Email & Password
- Google Sign-In
- Apple Sign-In (iOS)
- Anonymous browsing (read-only)

Phone authentication is not included in v1.0.

---

# User Lifecycle

```text
Install App
    ↓
Splash
    ↓
Authentication Check
    ↓
Authenticated?
 ├── No → Login/Register
 └── Yes → Profile Complete?
                ├── No → Onboarding
                └── Yes → Discover Map
```

---

# Authentication Rules

- Firebase Authentication is the source of truth.
- UID never changes.
- Email verification required before posting.
- Anonymous users cannot create content.
- Business accounts start as normal users until approved.

---

# Onboarding

Required fields:

- Display name
- Username (unique)
- Avatar (optional)
- City
- Accept Terms

Username:
- 3–20 chars
- lowercase
- unique
- immutable after creation (v1.0)

---

# Firestore User Schema

```yaml
users:
  uid: string
  username: string
  displayName: string
  avatarUrl: string?
  city: string
  role: user|verified_business|admin
  emailVerified: bool
  createdAt: timestamp
  updatedAt: timestamp
```

---

# Feature Structure

features/auth/

- application/
- data/
- domain/
- presentation/
- services/

---

# Repository

AuthRepository

Methods:

- signIn()
- signUp()
- signOut()
- signInWithGoogle()
- signInWithApple()
- sendVerificationEmail()
- reloadUser()
- completeProfile()

---

# Riverpod

Use AsyncNotifier.

UI observes AsyncValue.

Authentication state drives GoRouter redirects.

---

# Routing Rules

Unauthenticated:
- Login
- Register

Authenticated but incomplete:
- Onboarding

Authenticated:
- Discover

---

# Error Handling

Handle:

- Invalid credentials
- Weak password
- Email already exists
- Network unavailable
- Cancelled sign in

Show friendly localized messages.

---

# Security

Never store passwords.

Use Firebase tokens only.

Secure local secrets using flutter_secure_storage.

---

# Tests

Unit:
- AuthRepository
- Username validator

Widget:
- Login
- Register
- Onboarding

Integration:
- Full registration flow
- Logout flow
- Google login

---

# Acceptance Criteria

- Authentication works
- Email verification works
- Onboarding works
- Username uniqueness enforced
- Routing redirects correctly
- Tests pass

---

# Antigravity Prompt

Implement the complete authentication module following the Master Architecture.

Do not implement any feature outside authentication.

Use Firebase Authentication.

Use Riverpod AsyncNotifier.

Connect routing to auth state.

Run:
- flutter analyze
- flutter test

Update DEVELOPMENT_REPORT.md when finished.
