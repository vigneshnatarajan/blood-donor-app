# 🩸 Blood Donor App - Complete Setup Guide

This guide documents all the fixes and configurations needed to set up and run the Blood Donor App on Windows.

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Project Setup](#project-setup)
3. [Common Issues & Fixes](#common-issues--fixes)
4. [Firebase Configuration](#firebase-configuration)
5. [Android Configuration](#android-configuration)
6. [Building & Installing APK](#building--installing-apk)
7. [Running the App](#running-the-app)

---

## Prerequisites

### Required Software

- **Flutter SDK** (Latest stable version)
- **Android Studio** (for Android development)
- **Node.js** (for Firebase CLI)
- **Git** (for version control)

### Verify Installations

```powershell
# Check Flutter
flutter --version

# Check Dart
dart --version

# Check Java (comes with Android Studio)
java -version
```

---

## Project Setup

### 1. Create Flutter Project

```powershell
# Create new Flutter project
flutter create blood_donor_app

# Navigate into project
cd blood_donor_app
```

### 2. Create Folder Structure

```powershell
# Create required folders
mkdir -p lib/models
mkdir -p lib/services
mkdir -p lib/screens
```

### 3. Copy All Generated Files

Copy the following files from the artifact into your project:

- `pubspec.yaml` → Root directory
- `lib/main.dart`
- `lib/models/user_model.dart`
- `lib/services/auth_service.dart`
- `lib/services/db_service.dart`
- `lib/screens/login_screen.dart`
- `lib/screens/home_screen.dart`
- `lib/screens/create_request_screen.dart`

### 4. Install Dependencies

```powershell
flutter pub get
```

---

## Common Issues & Fixes

### Issue 1: Running Flutter as Root (WSL/Linux)

**Error:**
```
Woah! You appear to be trying to run flutter as root.
```

**Fix:**
```bash
# Exit root user
exit

# Create regular user
sudo adduser flutterdev
sudo usermod -aG sudo flutterdev

# Switch to regular user
su - flutterdev

# Copy project to user's home
sudo cp -r /root/demo-app/blood_donor_app ~/
cd ~/blood_donor_app
sudo chown -R flutterdev:flutterdev .
```

---

### Issue 2: No Android Device Found (WSL2)

**Problem:** WSL2 cannot directly access Android devices/emulators.

**Solution A: Use Windows Flutter (Recommended)**

Install Flutter natively on Windows instead of WSL:

1. Download Flutter SDK for Windows
2. Extract to `C:\src\flutter`
3. Add to PATH: `C:\src\flutter\bin`
4. Copy project to Windows filesystem

**Solution B: Use Web Version**

```powershell
# Run in Chrome (works in WSL)
flutter run -d chrome
```

---

### Issue 3: Developer Mode Required (Windows)

**Error:**
```
Building with plugins requires symlink support.
Please enable Developer Mode in your system settings.
```

**Fix:**

```powershell
# Open Developer Settings
start ms-settings:developers

# Then toggle "Developer Mode" to ON
```

**Or via Registry (Admin PowerShell):**

```powershell
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" /t REG_DWORD /f /v "AllowDevelopmentWithoutDevLicense" /d "1"
```

**After enabling:**

```powershell
flutter clean
flutter pub get
```

---

### Issue 4: JAVA_HOME Not Set

**Error:**
```
ERROR: JAVA_HOME is not set and no 'java' command could be found in your PATH.
```

**Fix: Set JAVA_HOME Temporarily**

```powershell
# Set for current session
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

# Verify
java -version
```

**Fix: Set JAVA_HOME Permanently**

```powershell
# Via PowerShell (Admin)
[System.Environment]::SetEnvironmentVariable("JAVA_HOME", "C:\Program Files\Android\Android Studio\jbr", [System.EnvironmentVariableTarget]::Machine)

# Restart PowerShell, then verify
java -version
```

**Via GUI:**

1. Press `Windows + X` → System
2. Advanced system settings
3. Environment Variables
4. System variables → New
   - Name: `JAVA_HOME`
   - Value: `C:\Program Files\Android\Android Studio\jbr`
5. Edit `Path` → Add: `%JAVA_HOME%\bin`
6. Restart terminal

---

### Issue 5: Gradle Command Not Found

**Error:**
```
gradlew : The term 'gradlew' is not recognized
```

**Fix:**

```powershell
# Use .\ prefix in PowerShell
cd android
.\gradlew signingReport

# NOT: gradlew signingReport
```

---

### Issue 6: CMake/Ninja Error (Linux Desktop Build)

**Error:**
```
CMake Error: CMake was unable to find a build program corresponding to "Ninja"
```

**Fix: Install Build Tools (Ubuntu/Debian)**

```bash
sudo apt-get update
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev
```

**Or: Skip Linux Build**

```powershell
# Use Chrome or Android instead
flutter run -d chrome
flutter run -d android
```

---

## Firebase Configuration

### 1. Install Firebase CLI

```powershell
# Install Node.js first from https://nodejs.org/

# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login
```

### 2. Install FlutterFire CLI

```powershell
# Activate FlutterFire CLI
dart pub global activate flutterfire_cli

# Add to PATH (if not already)
$env:PATH += ";$env:USERPROFILE\AppData\Local\Pub\Cache\bin"
```

### 3. Configure Firebase

```powershell
# Navigate to project
cd C:\Users\YOUR_USERNAME\blood_donor_app

# Run FlutterFire configuration
flutterfire configure

# Follow prompts:
# 1. Select or create Firebase project
# 2. Select platforms: Android, iOS, Web (use spacebar)
# 3. Press Enter
```

This creates `lib/firebase_options.dart` automatically!

### 4. Update main.dart

Add import at the top of `lib/main.dart`:

```dart
import 'firebase_options.dart';
```

Uncomment this line in `main()`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform, // UNCOMMENT THIS
);
```

### 5. Enable Firebase Services

**Enable Authentication:**

1. Firebase Console → Authentication → Get Started
2. Sign-in method tab → Enable "Google"
3. Select support email → Save

**Create Firestore Database:**

1. Firebase Console → Firestore Database → Create database
2. Select "Start in test mode" (for POC)
3. Choose location (us-central or nearest)
4. Click Enable

**Set Firestore Security Rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## Android Configuration

### 1. Update Gradle Files (Kotlin DSL)

#### File: `android/build.gradle.kts`

Add buildscript block at the top:

```kotlin
buildscript {
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ... rest of the file stays the same
```

#### File: `android/app/build.gradle.kts`

**Add plugin at the top:**

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // ADD THIS LINE
}
```

**Update minSdk:**

```kotlin
android {
    // ...
    
    defaultConfig {
        applicationId = "com.example.blood_donor_app"
        minSdk = 21  // CHANGE FROM flutter.minSdkVersion to 21
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
}
```

### 2. Download google-services.json

**Via FlutterFire (Automatic):**

```powershell
flutterfire configure
# This downloads it automatically!
```

**Via Firebase Console (Manual):**

1. Firebase Console → Project Settings
2. Scroll to "Your apps" → Select Android app
3. If no Android app exists:
   - Click Android icon
   - Package name: `com.example.blood_donor_app`
   - Register app
4. Download `google-services.json`
5. Place in `android/app/google-services.json`

```powershell
# Move from Downloads
Move-Item "$env:USERPROFILE\Downloads\google-services.json" "android\app\google-services.json"
```

### 3. Get SHA-1 Certificate Fingerprint

```powershell
# Set JAVA_HOME
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

# Navigate to android folder
cd android

# Get signing report
.\gradlew signingReport

# Look for output:
# SHA1: A1:B2:C3:D4:E5:F6:G7:H8:I9:J0:K1:L2:M3:N4:O5:P6:Q7:R8:S9:T0
#       ^^^ COPY THIS VALUE ^^^
```

### 4. Add SHA-1 to Firebase

1. Firebase Console → Project Settings
2. Scroll to your Android app
3. SHA certificate fingerprints section
4. Click "Add fingerprint"
5. Paste SHA-1
6. Click Save

### 5. Create Android Emulator (Optional)

**Via Android Studio GUI:**

1. Android Studio → More Actions → Virtual Device Manager
2. Create Device → Select Pixel 5 → Next
3. Download system image (Android 11 - R)
4. Select "R" → Next → Finish
5. Click Play button to start emulator

**Verify:**

```powershell
flutter devices

# Should show:
# Pixel 5 API 30 (mobile) • emulator-5554 • android
```

---

## Building & Installing APK

### Build APK

**Debug APK (for testing):**

```powershell
cd C:\Users\YOUR_USERNAME\blood_donor_app

flutter build apk --debug
```

**Release APK (optimized):**

```powershell
flutter build apk --release
```

**Split APKs (smaller file size):**

```powershell
flutter build apk --split-per-abi
```

### Find Built APK

```powershell
# Debug APK location
dir build\app\outputs\flutter-apk\app-debug.apk

# Release APK location
dir build\app\outputs\flutter-apk\app-release.apk

# Copy to desktop
Copy-Item "build\app\outputs\flutter-apk\app-release.apk" "$env:USERPROFILE\Desktop\BloodDonor.apk"
```

### Install APK on Android Device

**Method 1: Via USB**

```powershell
# 1. Enable Developer Options on phone:
#    Settings → About Phone → Tap "Build Number" 7 times

# 2. Enable USB Debugging:
#    Settings → Developer Options → USB Debugging (ON)

# 3. Connect phone via USB

# 4. Verify connection
adb devices

# 5. Install APK
adb install build\app\outputs\flutter-apk\app-release.apk
```

**Method 2: Transfer File**

1. Copy APK to desktop (command above)
2. Transfer via:
   - Email
   - Google Drive
   - WhatsApp/Telegram
   - USB file transfer
3. On phone: Open file → Install
4. Enable "Install from unknown sources" if prompted

---

## Running the App

### Run on Chrome (Web)

```powershell
flutter run -d chrome
```

### Run on Android Emulator

```powershell
# Start emulator from Android Studio first

# Then run
flutter run

# Or specify device
flutter run -d emulator-5554
```

### Run on Physical Device

```powershell
# Connect via USB, enable USB debugging

# Check connection
flutter devices

# Run
flutter run
```

### Hot Reload During Development

While app is running:
- Press `r` → Hot reload (fast)
- Press `R` → Hot restart (full reload)
- Press `q` → Quit

---

## Project Structure

```
blood_donor_app/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts          (Updated: added plugin, minSdk)
│   │   └── google-services.json      (Downloaded from Firebase)
│   └── build.gradle.kts              (Updated: added buildscript)
├── lib/
│   ├── models/
│   │   └── user_model.dart           (User & BloodRequest models)
│   ├── services/
│   │   ├── auth_service.dart         (Google Sign In)
│   │   └── db_service.dart           (Firestore operations)
│   ├── screens/
│   │   ├── login_screen.dart         (Login UI)
│   │   ├── home_screen.dart          (Main app with tabs)
│   │   └── create_request_screen.dart (Create blood request)
│   ├── firebase_options.dart         (Generated by flutterfire)
│   └── main.dart                     (App entry point)
└── pubspec.yaml                      (Dependencies)
```

---

## Firebase Costs (Free Tier)

### Spark Plan (FREE)

- ✅ **Authentication:** Unlimited users
- ✅ **Firestore:** 50,000 reads/day, 20,000 writes/day
- ✅ **Storage:** 1 GB
- ✅ **Network:** 10 GB/month

**You can run FREE with ~500-1000 daily active users!**

---

## Troubleshooting

### App Crashes on Launch

```powershell
# Check logs
flutter logs

# Common issues:
# 1. Firebase not initialized → Run flutterfire configure
# 2. Missing google-services.json → Download from Firebase
# 3. SHA-1 not added → Add to Firebase Console
```

### Google Sign-In Fails

**Check:**
1. ✅ SHA-1 added to Firebase Console
2. ✅ Google Sign-In enabled in Firebase Authentication
3. ✅ google-services.json in `android/app/`
4. ✅ Correct package name in Firebase

### Build Errors

```powershell
# Clean and rebuild
flutter clean
flutter pub get
flutter build apk --debug
```

### "Execution failed for task ':app:processDebugGoogleServices'"

**Issue:** Package name mismatch

**Fix:** Check `google-services.json` package name matches `android/app/build.gradle.kts`:

```json
// In google-services.json
"package_name": "com.example.blood_donor_app"
```

```kotlin
// In android/app/build.gradle.kts
applicationId = "com.example.blood_donor_app"
```

---

## Quick Command Reference

```powershell
# Setup
flutter pub get
flutter clean

# Run
flutter run -d chrome          # Web
flutter run -d android         # Android
flutter run                    # Default device

# Build
flutter build apk --debug      # Debug APK
flutter build apk --release    # Release APK

# Install
adb install build\app\outputs\flutter-apk\app-release.apk

# Debug
flutter logs                   # View logs
flutter doctor -v              # Check setup
flutter devices                # List devices

# Firebase
flutterfire configure          # Setup Firebase

# Gradle
cd android
.\gradlew signingReport        # Get SHA-1
.\gradlew clean                # Clean Android build
```

---

## Testing Checklist

- ✅ App launches without errors
- ✅ Login screen appears
- ✅ Google Sign-In works
- ✅ Profile created in Firestore
- ✅ Can toggle donor status
- ✅ Can update blood group
- ✅ Can create blood request
- ✅ Requests appear in real-time
- ✅ Can logout successfully

---

## Support

**Common Resources:**
- Flutter Docs: https://docs.flutter.dev/
- Firebase Docs: https://firebase.google.com/docs
- FlutterFire: https://firebase.flutter.dev/

**Check Setup:**
```powershell
flutter doctor -v
```

---

## License

This is a POC (Proof of Concept) project for educational purposes.

---

**🎉 Setup Complete! You're ready to build and deploy your Blood Donor App!**