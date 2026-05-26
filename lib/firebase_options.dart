// IMPORTANT: Run `flutterfire configure` to generate this file with your real Firebase project credentials.
// Steps:
//   1. dart pub global activate flutterfire_cli
//   2. flutterfire configure
//   3. Select your Firebase project
//   4. This file will be auto-generated with your actual keys
//
// This is a placeholder file showing the required structure.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
      return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Unsupported platform: $defaultTargetPlatform');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC2nDj1OUSahr8TwdPrSok1ql8IUXFLCdY',
    appId: '1:274290144064:android:404bdbefbda09ac66b40a5',
    messagingSenderId: '274290144064',
    projectId: 'nucems-e9c96',
    storageBucket: 'nucems-e9c96.firebasestorage.app',
  );

  // TODO: Replace with your actual Firebase config after running `flutterfire configure`

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCpsdVEEj0rpkxzT9Nc5X7H68W0yW-_bwM',
    appId: '1:274290144064:ios:4cf2167843222dce6b40a5',
    messagingSenderId: '274290144064',
    projectId: 'nucems-e9c96',
    storageBucket: 'nucems-e9c96.firebasestorage.app',
    iosBundleId: 'com.example.nucemsFlutter',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAPkRzMhZYmH7xfJ02ivsazSNnhjg1oHc0',
    appId: '1:274290144064:web:88f75967c7dd86f06b40a5',
    messagingSenderId: '274290144064',
    projectId: 'nucems-e9c96',
    authDomain: 'nucems-e9c96.firebaseapp.com',
    storageBucket: 'nucems-e9c96.firebasestorage.app',
    measurementId: 'G-VVWQSNQN06',
  );

}