# MongoDB Complete Setup Guide
## For Flutter + FastAPI + MongoDB Authentication App

---

This guide provides step-by-step instructions to set up MongoDB for your authentication app.

---

## Table of Contents
1. [Install MongoDB](#part-1-install-mongodb)
2. [Configure MongoDB](#part-2-configure-mongodb)
3. [Backend Setup](#part-3-backend-setup)
4. [Flutter Setup](#part-4-flutter-setup)
5. [Run the Application](#part-5-run-the-application)

---

## PART 1: INSTALL MONGODB

### Option A: Install MongoDB Community Server (Local)

#### Windows:
1. Download MongoDB Community Server:
   - Go to: https://www.mongodb.com/try/download/community
   - Select:
     - Version: 7.0 (or latest)
     - Package: MSI
     - Platform: Windows
2. Run the MSI installer
3. Follow the installation wizard
4. **IMPORTANT**: Choose "Complete" installation
5. Install MongoDB as a Windows Service (recommended)

#### Verify Installation:
```bash
# Open command prompt and run:
mongosh --version
```

If you see a version number, MongoDB is installed correctly!

### Option B: MongoDB Atlas (Cloud - Recommended for Beginners)

1. Go to: https://www.mongodb.com/cloud/atlas
2. Create a free account
3. Create a free cluster:
   - Click "Build a Database"
   - Choose "Free" tier (M0)
   - Select a provider (AWS/Google Cloud)
   - Select a region closest to you
4. Create username/password for database access
5. **IMPORTANT**: Save the password somewhere!
6. Click "Create Database User"
7. Under "Network Access", click "Add IP Address" and select "Allow Access from Anywhere" (0.0.0.0/0) for development
8. Click "Finish and Close"
9. Click "Connect" → "Connect your application"
10. Copy the connection string (looks like: mongodb+srv://...)

---

## PART 2: CONFIGURE MONGODB

### For Local MongoDB:

#### Start MongoDB Service:
```bash
# Windows (as Administrator)
net start MongoDB
```

#### Or run manually:
```bash
"C:\Program Files\MongoDB\Server\7.0\bin\mongod.exe"
```

The default connection URL is: `mongodb://localhost:27017`

### For MongoDB Atlas:

Your connection string will be like:
```
mongodb+srv://myusername:mypassword@cluster0.mongodb.net/?retryWrites=true&w=majority
```

Replace `myusername` and `mypassword` with your actual credentials!

---

## PART 3: BACKEND SETUP

### Step 1: Install Python Dependencies

```bash
cd backend

# Install dependencies
pip install -r requirements.txt

# Or install individually:
pip install fastapi uvicorn pydantic bcrypt pymongo python-multipart
```

### Step 2: Configure MongoDB Connection

Open `backend/main.py` and find this section:

```python
# MongoDB Connection String
# For local MongoDB: "mongodb://localhost:27017"
# For MongoDB Atlas: "mongodb+srv://username:password@cluster.mongodb.net/dbname"
MONGO_URI = os.getenv("MONGO_URI", "mongodb://localhost:27017")
```

#### For Local MongoDB:
No changes needed - it defaults to `mongodb://localhost:27017`

#### For MongoDB Atlas:
Set the environment variable:
```bash
# Windows
set MONGO_URI=mongodb+srv://your_connection_string_here

# Or edit the code directly:
MONGO_URI = "mongodb+srv://your_connection_string_here"
```

### Step 3: Run the Backend

```bash
cd backend
uvicorn main:app --reload
```

You should see:
```
✓ Connected to MongoDB: firebase_auth_app
INFO: Uvicorn running on http://127.0.0.1:8000
```

---

## PART 4: FLUTTER SETUP

### Step 1: Create Flutter Project (if not done)

```bash
flutter create mongodb_auth_app
cd mongodb_auth_app
```

### Step 2: Copy App Files

Copy all files from `app/lib/` to your Flutter project's `lib/` folder.

### Step 3: Update Dependencies

Open `pubspec.yaml` and ensure it has:
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6
  provider: ^6.1.1
  dio: ^5.4.0
```

Run:
```bash
flutter pub get
```

### Step 4: Run the App

```bash
flutter run
```

---

## PART 5: RUN THE APPLICATION

### Step 1: Start MongoDB

**For Local:**
```bash
# Start MongoDB service
net start MongoDB
```

**For Atlas:**
Make sure your cluster is running in the MongoDB Atlas dashboard.

### Step 2: Run Backend

```bash
cd backend
uvicorn main:app --reload
```

### Step 3: Run Flutter App

```bash
cd mongodb_auth_app
flutter run
```

---

## TESTING THE API

### Using curl (or Postman):

#### Register:
```bash
curl -X POST http://localhost:8000/register \
  -H "Content-Type: application/json" \
  -d '{"full_name": "John Doe", "email": "john@example.com", "password": "password123", "confirm_password": "password123"}'
```

#### Login:
```bash
curl -X POST http://localhost:8000/login \
  -H "Content-Type: application/json" \
  -d '{"email": "john@example.com", "password": "password123"}'
```

---

## DATABASE STRUCTURE

When you register a user, MongoDB will create:
- **Database**: `firebase_auth_app`
- **Collection**: `users`
- **Document**:
```json
{
  "_id": "unique_object_id",
  "email": "john@example.com",
  "full_name": "John Doe",
  "password": "$2b$12$hashed_password_here"
}
```

---

## COMMON ISSUES & SOLUTIONS

### Issue 1: "Connection refused"
- Make sure MongoDB is running: `net start MongoDB`
- Check MongoDB is on default port 27017

### Issue 2: "MongoTimeoutException"
- For Atlas: Check your connection string is correct
- Check your IP is whitelisted in Atlas dashboard

### Issue 3: "Database connection not available"
- Check MongoDB URI in main.py
- Make sure MongoDB is running

### Issue 4: "Email already registered"
- This is expected! The email is already in the database
- Try a different email or login with existing account

---

## SECURITY NOTES

### For Production:
1. Don't hardcode MongoDB URIs in code - use environment variables
2. Use strong passwords
3. Enable authentication in MongoDB
4. Use connection pooling
5. Validate all inputs

---

## QUICK REFERENCE

### Project Structure
```
mongodb_auth_app/
├── backend/
│   ├── main.py                 # FastAPI app with MongoDB
│   └── requirements.txt        # Python dependencies
├── lib/
│   ├── main.dart               # App entry point
│   ├── config/                 # Configuration
│   ├── models/                 # Data models
│   ├── providers/              # State management
│   ├── services/              # API services
│   ├── screens/               # UI screens
│   └── widgets/               # Reusable widgets
└── pubspec.yaml                # Flutter dependencies
```

### API Endpoints
- `POST http://localhost:8000/register` - Register new user
- `POST http://localhost:8000/login` - Login user
- `GET http://localhost:8000/user/{userId}` - Get user info
- `GET http://localhost:8000/health` - Health check

### MongoDB Connection
- Local: `mongodb://localhost:27017`
- Atlas: `mongodb+srv://username:password@cluster...`

---

**Happy Coding! 🎉**