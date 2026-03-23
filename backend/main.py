"""
FastAPI Backend with MongoDB Authentication
============================================

This backend provides REST API endpoints for user registration and login.
Data is stored in MongoDB database.

Stack:
- FastAPI: Web framework
- MongoDB: Database (using pymongo)
- bcrypt: Password hashing
- pydantic: Data validation

To run:
    uvicorn main:app --reload

Endpoints:
    POST /register - Register new user
    POST /login   - Login user
    GET  /user/{user_id} - Get user by ID
"""

from fastapi import FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, EmailStr, Field
from typing import Optional
import bcrypt
from pymongo import MongoClient
from bson import ObjectId
import json

# ====================
# MongoDB Configuration
# ====================

# MongoDB Connection String
# For local MongoDB: "mongodb://localhost:27017"
# For MongoDB Atlas: your connection string below
MONGO_URI = "mongodb+srv://it21101106:it21101106@cluster0.tmdqz17.mongodb.net/"

# Database and Collection names
DATABASE_NAME = "firebase_auth_app"
USERS_COLLECTION = "users"

# Connect to MongoDB
try:
    client = MongoClient(MONGO_URI)
    db = client[DATABASE_NAME]
    users_collection = db[USERS_COLLECTION]
    print(f"Connected to MongoDB: {DATABASE_NAME}")
except Exception as e:
    print(f"MongoDB connection error: {e}")
    users_collection = None

# ====================
# FastAPI App Setup
# ====================

app = FastAPI(
    title="Firebase Auth API",
    description="Authentication API with MongoDB",
    version="1.0.0"
)

# CORS Configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins for development
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ====================
# Pydantic Models
# ====================

class UserRegister(BaseModel):
    """Model for user registration"""
    full_name: str = Field(..., min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(..., min_length=6)
    confirm_password: str

class UserLogin(BaseModel):
    """Model for user login"""
    email: EmailStr
    password: str

class UserResponse(BaseModel):
    """Model for user response (without password)"""
    id: str
    email: str
    full_name: str

class AuthResponse(BaseModel):
    """Model for authentication response"""
    success: bool
    message: str
    data: Optional[UserResponse] = None

# ====================
# Helper Functions
# ====================

def serialize_user(user) -> dict:
    """Convert MongoDB document to JSON-serializable dict"""
    if user is None:
        return None
    return {
        "id": str(user.get("_id", "")),
        "email": user.get("email", ""),
        "full_name": user.get("full_name", "")
    }

def hash_password(password: str) -> str:
    """Hash a password using bcrypt"""
    salt = bcrypt.gensalt()
    hashed = bcrypt.hashpw(password.encode('utf-8'), salt)
    return hashed.decode('utf-8')

def verify_password(password: str, hashed_password: str) -> bool:
    """Verify a password against a hash"""
    return bcrypt.checkpw(password.encode('utf-8'), hashed_password.encode('utf-8'))

# ====================
# API Endpoints
# ====================

@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "Firebase Auth API with MongoDB",
        "version": "1.0.0",
        "status": "running"
    }

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    # Check MongoDB connection
    mongo_status = "connected" if users_collection is not None else "disconnected"
    
    return {
        "status": "healthy",
        "database": mongo_status
    }

@app.post("/register", response_model=AuthResponse)
async def register(user: UserRegister):
    """
    Register a new user
    
    Args:
        user: User registration data
        
    Returns:
        AuthResponse with success status and user data
    """
    # Validate password match
    if user.password != user.confirm_password:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Passwords do not match"
        )
    
    # Validate password strength
    if len(user.password) < 6:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password must be at least 6 characters"
        )
    
    # Check if user already exists
    if users_collection is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Database connection not available"
        )
    
    existing_user = users_collection.find_one({"email": user.email})
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered"
        )
    
    # Hash password
    hashed_password = hash_password(user.password)
    
    # Create user document
    user_data = {
        "email": user.email,
        "full_name": user.full_name,
        "password": hashed_password,
        "created_at": "auto"
    }
    
    # Insert into MongoDB
    result = users_collection.insert_one(user_data)
    
    # Return response
    return AuthResponse(
        success=True,
        message="User registered successfully",
        data=UserResponse(
            id=str(result.inserted_id),
            email=user.email,
            full_name=user.full_name
        )
    )

@app.post("/login", response_model=AuthResponse)
async def login(user: UserLogin):
    """
    Login user
    
    Args:
        user: User login data (email and password)
        
    Returns:
        AuthResponse with success status and user data
    """
    if users_collection is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Database connection not available"
        )
    
    # Find user by email
    existing_user = users_collection.find_one({"email": user.email})
    
    if not existing_user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )
    
    # Verify password
    if not verify_password(user.password, existing_user.get("password", "")):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )
    
    # Return response with user data
    return AuthResponse(
        success=True,
        message="Login successful",
        data=UserResponse(
            id=str(existing_user.get("_id", "")),
            email=existing_user.get("email", ""),
            full_name=existing_user.get("full_name", "")
        )
    )

@app.get("/user/{user_id}", response_model=UserResponse)
async def get_user(user_id: str):
    """
    Get user by ID
    
    Args:
        user_id: MongoDB ObjectId as string
        
    Returns:
        User data
    """
    if users_collection is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Database connection not available"
        )
    
    try:
        user = users_collection.find_one({"_id": ObjectId(user_id)})
    except Exception:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid user ID"
        )
    
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    return UserResponse(
        id=str(user.get("_id", "")),
        email=user.get("email", ""),
        full_name=user.get("full_name", "")
    )

# ====================
# Run the App
# ====================

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="127.0.0.1", port=8000)