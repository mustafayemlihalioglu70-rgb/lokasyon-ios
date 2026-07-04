# Lokasyon Engineering Handbook
# 02_PROJECT_SETUP.md

# Objective

This sprint creates the production-ready Flutter foundation for Lokasyon.

No business logic or UI implementation is allowed in this sprint.

Only project infrastructure shall be created.

---

# Target Outcome

At the end of this sprint the project must:

- Compile successfully
- Run on Android
- Run on iOS
- Connect to Firebase
- Contain the complete folder architecture
- Pass flutter analyze
- Pass flutter test

---

# Required Environment

Flutter Stable (latest)

Android Studio (latest)

Xcode (latest)

VS Code supported

Git

Firebase CLI

FlutterFire CLI

---

# Create Project

Project Name

lokasyon

Organization

com.lokasyon.app

Package names

Android

com.lokasyon.app

iOS

com.lokasyon.app

---

# Required Packages

State

- flutter_riverpod
- riverpod_annotation

Routing

- go_router

Firebase

- firebase_core
- firebase_auth
- cloud_firestore
- firebase_storage
- firebase_messaging
- firebase_analytics
- firebase_crashlytics
- firebase_performance
- cloud_functions

Maps

- google_maps_flutter
- geolocator

Storage

- isar
- isar_flutter_libs

Networking

- dio

Utilities

- freezed_annotation
- json_annotation
- permission_handler
- cached_network_image
- flutter_animate
- camera
- mobile_scanner
- intl
- logger
- flutter_secure_storage
- connectivity_plus
- package_info_plus
- device_info_plus

Dev Dependencies

- build_runner
- riverpod_generator
- freezed
- json_serializable
- isar_generator

---

# Folder Structure

lib/

app/
core/
shared/

features/

auth/
discover/
social_feed/
memories/
events/
business/
profile/
notifications/
settings/

Each feature contains:

application/
data/
domain/
presentation/
services/

---

# Analysis Options

Enable strict analyzer.

Warnings are treated as errors.

No deprecated APIs.

No unused imports.

No dynamic typing unless required.

---

# Firebase Configuration

Initialize Firebase.

Create environments:

development

production

Configure:

Android

iOS

Firestore

Storage

Messaging

Crashlytics

Performance

---

# Google Maps

Configure Android API Key.

Configure iOS API Key.

Location permission must be requested only when required.

---

# Riverpod

Use only code generation.

No ProviderScope nesting.

Use AsyncNotifier and Notifier.

No StateNotifier.

---

# Build Runner

Use watch mode during development.

Regenerate code after every model or provider change.

---

# Coding Standards

One class per file.

One widget per file.

Meaningful file names.

No TODO comments.

No fake repositories.

---

# Verification Checklist

[ ] flutter pub get

[ ] flutterfire configure

[ ] dart run build_runner build --delete-conflicting-outputs

[ ] flutter analyze

[ ] flutter test

[ ] App launches successfully

---

# Deliverables

A clean production-ready Flutter project with no feature implementation.

---

# Antigravity Prompt

You are implementing Sprint 1 of Lokasyon.

Only create project infrastructure.

Do not implement screens.

Do not implement Firebase business logic.

Do not implement repositories.

Create the complete architecture exactly as defined.

The project must compile successfully.

Run flutter analyze.

Run flutter test.

Generate DEVELOPMENT_REPORT.md summarizing every change.
