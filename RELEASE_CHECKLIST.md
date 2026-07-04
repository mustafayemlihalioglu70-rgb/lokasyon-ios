# Lokasyon v1.0 Production Release Checklist

Use this checklist to prepare and verify release candidate (RC) builds of Lokasyon for both Google Play Store and Apple App Store.

---

## 1. App Protection & Authentication Hardening
- [ ] **Android Play Integrity API:**
  - Enable Play Integrity API in the Google Play Console under **Release > App Integrity**.
  - Configure SHA-256 fingerprint in Firebase Project Settings.
- [ ] **iOS App Attest & DeviceCheck:**
  - Enable App Attest capability in the Apple Developer Account provisioning profiles.
  - Setup DeviceCheck keys and upload to Firebase Console.
- [ ] **Firebase App Check Activation:**
  - Verify App Check is configured to use Play Integrity (Android) and App Attest (iOS) in production.
  - Set the token TTL according to expected session length.

---

## 2. Code Shrinking & Obfuscation
- [ ] **Android Proguard/R8 Rules:**
  - Verify `minifyEnabled true` and `shrinkResources true` are active in `android/app/build.gradle`.
  - Add custom keep rules in `android/app/proguard-rules.pro` for third-party libraries (e.g. Isar, Google Maps) if needed.
- [ ] **iOS Symbol Stripping:**
  - Ensure Xcode project is set to strip debug symbols for release configurations.
- [ ] **Flutter Build Obfuscation Command:**
  - Compile the release builds using the obfuscation command:
    ```bash
    flutter build apk --obfuscate --split-debug-info=build/app/outputs/symbols
    flutter build appbundle --obfuscate --split-debug-info=build/app/outputs/symbols
    flutter build ipa --obfuscate --split-debug-info=build/ios/outputs/symbols
    ```

---

## 3. Store Metadata & Creative Assets
- [ ] **Store Images & Screenshots:**
  - **Android:** Minimum 2 screenshots (max 8), 1024x500 feature graphic, 512x512 high-res app icon.
  - **iOS:** 6.5-inch screenshots (iPhone 13/14 Pro Max), 5.5-inch screenshots (iPhone 8 Plus), 12.9-inch iPad screenshots (if applicable).
- [ ] **Store Copywriting:**
  - Compelling short and long descriptions outlining main features (Discover, social feed, interactive map, city scores).
  - App categorization (Social/Navigation).
- [ ] **Support & Contact Info:**
  - Valid support email address.
  - Support website URL.

---

## 4. GDPR / KVKK & Legal Compliance
- [ ] **Privacy Policy:**
  - Publish the privacy policy at a public URL (e.g., `https://lokasyon.app/privacy`).
  - Configure the privacy policy URL in Google Play Console and App Store Connect.
- [ ] **In-App GDPR/KVKK Consent dialog:**
  - Ensure the consent prompt works on fresh installs.
  - Verify that analytics/crash reporting toggles are initialized as disabled by default and only enabled after user consent.
  - Verify settings "Gizlilik" screen is functional and records choices (`consentVersion`, `acceptedAt`, and `appVersion`).
- [ ] **Account Deletion Request:**
  - Verify that users can request account deletion (required by Apple App Store Guidelines).

---

## 5. Build Signing & Credentials
- [ ] **Android Keystore Signing:**
  - Verify `key.properties` is configured correctly on the build machine.
  - **Do NOT** commit `key.properties` or the keystore file (`.jks`) to git.
- [ ] **iOS Provisioning Profiles:**
  - Verify distribution certificates and provisioning profiles are updated in Apple Developer Portal.

---

## 6. Pre-Flight Verification Checks
- [ ] Run full test suite: `flutter test`.
- [ ] Run code analyzer: `flutter analyze` (must yield 0 errors/warnings).
- [ ] Verify no raw `print()` statements are included in release/production logs.
- [ ] Verify fallback defaults for Remote Config load properly if the device is offline on fresh launch.
