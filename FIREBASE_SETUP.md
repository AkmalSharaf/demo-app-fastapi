# Firebase Complete Setup Guide
## For Flutter + FastAPI Authentication App

---

This guide provides step-by-step instructions to set up Firebase for your authentication app. I assume you have ZERO knowledge about Firebase, so I'll explain everything in detail.

---

## Table of Contents
1. [Part 1: Create Firebase Project](#part-1-create-firebase-project)
2. [Part 2: Enable Firestore Database](#part-2-enable-firestore-database)
3. [Part 3: Flutter Setup (Frontend)](#part-3-flutter-setup-frontend)
4. [Part 4: FastAPI Setup (Backend)](#part-4-fastapi-setup-backend)
5. [Part 5: Run the Application](#part-5-run-the-application)

---

## PART 1: CREATE FIREBASE PROJECT

### Step 1: Go to Firebase Console
1. Open your browser and go to: **https://console.firebase.google.com/**
2. You need a Google account to sign in. If you don't have one, create one first.

### Step 2: Create a New Project
1. Click on **"Add project"** (big + button)
2. Enter your project name: `my-auth-app` (or any name you want)
3. Click **Continue**

### Step 3: Configure Google Analytics (Optional)
1. You can disable Google Analytics for now (it's optional)
2. Click **"Create project"**

### Step 4: Wait for Project Creation
1. Wait a moment while Firebase creates your project
2. When complete, click **Continue**

---

## PART 2: ENABLE FIRESTORE DATABASE

### Step 1: Go to Firestore
1. In the Firebase console, look at the left sidebar
2. Click on **"Firestore Database"** (under Build section)

### Step 2: Create Database
1. Click **"Create database"**
2. Choose location (select one closest to you, e.g., asia-northeast1)
3. **IMPORTANT**: Start in **"Test mode"** for development
   - Test mode allows all read/write for 30 days
   - Later you'll set proper security rules

### Step 3: Wait for Database Creation
1. Wait until the database is created
2. You'll see "Cloud Firestore" page when ready

---

## PART 3: FLUTTER SETUP (FRONTEND)

### Prerequisites
Make sure you have installed:
- **Flutter SDK**: https://flutter.dev/docs/get-started/install
- **Android Studio** (for Android development) or **Xcode** (for iOS)
- **VS Code** (recommended) or any code editor

### Step 1: Create Flutter Project

Open your terminal/command prompt and run:

```bash
# Navigate to your project folder
cd "c:/Users/AkmalSharaf/OneDrive/Documents/SLT Digital Lab/Demo app"

# Create new Flutter project
flutter create firebase_auth_app
```

### Step 2: Add Dependencies

Open the file `firebase_auth_app/pubspec.yaml` and add these dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  # State management
  provider: ^6.1.1
  
  # HTTP client
  dio: ^5.4.0
  
  # Firebase
  firebase_core: ^2.24.2
  cloud_firestore: ^4.14.0
  
  # For password visibility toggle
  # (included in Material already)

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
```

**IMPORTANT**: After saving, run:
```bash
cd firebase_auth_app
flutter pub get
```

### Step 3: Get Firebase Configuration Files

#### For Android:
1. In Firebase console, go to **Project Overview**
2. Click the **Android icon** (or "Add app" → "Android")
3. Enter package name: `com.example.firebase_auth_app`
4. Click **"Register app"**
5. Download `google-services.json`
6. Copy this file to: `firebase_auth_app/android/app/google-services.json`

#### For iOS:
1. In Firebase console, click the **iOS icon**
2. Enter iOS bundle ID: `com.example.firebaseAuthApp`
3. Download `GoogleService-Info.plist`
4. Add to Xcode project (we'll cover this later)

### Step 4: Configure Android Files

#### A. Update android/build.gradle
File: `android/build.gradle`

Find `buildscript` section and add:
```gradle
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.1.0'
        // ADD THIS LINE:
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

#### B. Update android/app/build.gradle
File: `android/app/build.gradle`

At the bottom of the file (after dependencies), add:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### Step 5: Configure iOS (if using Mac)

#### A. Update Podfile
File: `ios/Podfile`

Find and update:
```ruby
platform :ios, '13.0'  # or higher
```

#### B. Add GoogleService-Info.plist
1. Open Xcode: `open ios/Runner.xcworkspace`
2. Right-click Runner folder → "Add files to Runner"
3. Select `GoogleService-Info.plist`
4. Make sure "Copy items if needed" is checked

### Step 6: Copy App Files

Now copy the code files I created to your Flutter project:

```
Copy all files from app/lib/ to firebase_auth_app/lib/
```

Make sure the structure matches:
```
firebase_auth_app/
├── lib/
│   ├── main.dart
│   ├── config/
│   │   └── api_config.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   └── auth_response.dart
│   ├── providers/
│   │   └── auth_provider.dart
│   ├── services/
│   │   └── auth_service.dart
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── home_screen.dart
│   └── widgets/
│       ├── custom_button.dart
│       └── custom_text_field.dart
```

---

## PART 4: FASTAPI SETUP (BACKEND)

### Prerequisites
- **Python 3.8 or higher**: https://www.python.org/downloads/
- **pip** (comes with Python)

### Step 1: Copy Backend Files

Copy the `backend/` folder to your project:
```
Copy backend/ folder to firebase_auth_app/backend/
```

### Step 2: Get Firebase Admin SDK Service Account

This is CRITICAL for the backend to connect to Firebase.

1. Go to Firebase Console: **https://console.firebase.google.com/**
2. Open your project
3. Click the **Settings gear icon** (Project Settings)
4. Scroll down to "Service accounts"
5. Click **"Generate new private key"**
6. A JSON file will download
7. Rename it to: `serviceAccountKey.json`
8. Place it in: `firebase_auth_app/backend/serviceAccountKey.json`

⚠️ **IMPORTANT**: Keep this file SECRET! Never commit it to GitHub.

### Step 3: Set Up Virtual Environment

Open terminal/command prompt:

```bash
# Navigate to backend folder
cd firebase_auth_app/backend

# Create virtual environment (Windows)
python -m venv venv

# Activate virtual environment (Windows)
venv\Scripts\activate

# For Mac/Linux use:
# source venv/bin/activate
```

### Step 4: Install Dependencies

```bash
pip install -r requirements.txt
```

If you have issues, install packages individually:
```bash
pip install fastapi uvicorn[standard] pydantic pydantic[email] bcrypt firebase-admin python-multipart
```

### Step 5: Verify Firebase Connection

The backend is already configured to look for `serviceAccountKey.json`. When you run the backend, it should automatically connect to Firebase.

---

## PART 5: RUN THE APPLICATION

### Step 1: Run FastAPI Backend

**IMPORTANT**: Run backend FIRST, then Flutter app.

```bash
cd firebase_auth_app/backend

# Activate virtual environment if not already active
venv\Scripts\activate

# Run the server
uvicorn main:app --reload
```

You should see:
```
INFO: Uvicorn running on http://127.0.0.1:8000
```

### Step 2: Run Flutter App

Open a new terminal window:

```bash
cd firebase_auth_app

# Run on Android emulator
flutter run

# Or run on specific device
flutter run -d <device_id>
```

### Common Issues & Solutions

#### Issue 1: "Connection refused" in Flutter
- Make sure backend is running
- Check IP address in `lib/config/api_config.dart`
- For Android emulator: Use `http://10.0.2.2:8000` instead of `localhost`

#### Issue 2: "google-services.json not found"
- Make sure file is in correct location
- For Android: `android/app/google-services.json`

#### Issue 3: "Firebase not initialized"
- Check that you called `Firebase.initializeApp()` in main.dart

#### Issue 4: CORS errors
- Backend already has CORS enabled for all origins
- If still issues, check firewall settings

---

## FIRESTORE SECURITY RULES (For Production)

When you're ready to deploy to production, update your Firestore rules:

1. Go to Firebase Console → Firestore → Rules
2. Replace with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow authenticated users to read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow read access to all authenticated users
    match /users/{userId} {
      allow read: if request.auth != null;
    }
  }
}
```

Click **Publish** to save.

---

## QUICK REFERENCE

### Project Structure
```
firebase_auth_app/
├── backend/
│   ├── main.py                 # FastAPI app
│   ├── requirements.txt        # Python dependencies
│   └── serviceAccountKey.json  # Firebase admin key (YOUR FILE)
├── lib/
│   ├── main.dart               # App entry point
│   ├── config/                 # Configuration
│   ├── models/                 # Data models
│   ├── providers/              # State management
│   ├── services/               # API services
│   ├── screens/                # UI screens
│   └── widgets/                # Reusable widgets
├── android/app/
│   └── google-services.json    # Firebase config (YOUR FILE)
└── pubspec.yaml                # Flutter dependencies
```

### API Endpoints
- `POST http://localhost:8000/register` - Register new user
- `POST http://localhost:8000/login` - Login user
- `GET http://localhost:8000/user/{userId}` - Get user info

### Important URLs
- Firebase Console: https://console.firebase.google.com
- Flutter docs: https://docs.flutter.dev
- FastAPI docs: https://fastapi.tiangolo.com

---

## NEXT STEPS

After getting this basic auth working, you can:
1. Add more features (profile, products, cart, etc.)
2. Implement JWT tokens for better security
3. Add email verification
4. Set up proper Firestore security rules
5. Deploy backend to cloud (Render, Railway, etc.)

---

**Happy Coding! 🎉**