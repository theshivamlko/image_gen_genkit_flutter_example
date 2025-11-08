// Generated helper to provide FirebaseOptions from environment variables.
// This file reads values using flutter_dotenv (dotenv) so you can keep
// secrets out of source control. Create a `.env` file in the project root
// and set the required variables (see .env.example).

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // If you want platform-specific overrides (iOS/Android/web) you can
    // branch on defaultTargetPlatform or kIsWeb here. This example uses
    // the same env-based options for all platforms.
    return FirebaseOptions(
      apiKey: dotenv.env['ANDROID_API_KEY'] ?? '',
      appId: dotenv.env['ANDROID_APP_ID'] ?? '',
      messagingSenderId: dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '',
      projectId: dotenv.env['PROJECT_ID'] ?? '',
    );
  }
}

