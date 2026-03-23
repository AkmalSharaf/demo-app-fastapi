/// Flutter App - MongoDB Authentication Demo
/// ============================================
/// 
/// This is a complete Flutter application with MongoDB authentication.
/// Connect to FastAPI backend which uses MongoDB for data storage.
/// 
/// FILE STRUCTURE:
/// lib/
/// ├── main.dart                 # App entry point
/// ├── config/
/// │   └── api_config.dart       # API configuration
/// ├── models/
/// │   ├── user_model.dart       # User data model
/// │   └── auth_response.dart   # Authentication response model
/// ├── providers/
/// │   └── auth_provider.dart   # State management
/// ├── services/
/// │   └── auth_service.dart    # API service
/// ├── screens/
/// │   ├── login_screen.dart    # Login page
/// │   ├── register_screen.dart # Register page
/// │   └── home_screen.dart     # Home/Dashboard page
/// └── widgets/
///     ├── custom_button.dart    # Reusable button widget
///     └── custom_text_field.dart # Reusable text field widget
/// 
/// PREREQUISITES:
/// 1. Flutter SDK installed
/// 2. MongoDB installed locally or MongoDB Atlas account
/// 3. FastAPI backend running
/// 
/// SETUP STEPS:
/// 1. Create Flutter project: flutter create my_app
/// 2. Add dependencies to pubspec.yaml
/// 3. Start MongoDB
/// 4. Run backend: uvicorn main:app --reload
/// 5. Run: flutter run

library main_app;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';

void main() {
  // Run the app
  runApp(const MyApp());
}

/// Main Application Widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provide AuthProvider for state management
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'MongoDB Auth Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Primary color scheme - customize as needed
          primarySwatch: Colors.blue,
          primaryColor: const Color(0xFF2196F3), // Blue
          scaffoldBackgroundColor: Colors.white,
          
          // AppBar theme
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF2196F3),
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          
          // Button theme
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              elevation: 2,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          
          // Input decoration theme
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF2196F3),
                width: 2,
              ),
            ),
          ),
          
          // Color scheme
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            brightness: Brightness.light,
          ),
        ),
        
        // Start with Login Screen
        home: const LoginScreen(),
      ),
    );
  }
}