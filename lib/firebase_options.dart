
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBSGTwdyUTQVt1tsEBgJMSDCVXSyDnWHpA',
    appId: '1:634628631326:web:54e3e65da5f4fc2fc7370f',
    messagingSenderId: '634628631326',
    projectId: 'ecomerce-82283',
    authDomain: 'ecomerce-82283.firebaseapp.com',
    storageBucket: 'ecomerce-82283.firebasestorage.app',
    measurementId: 'G-HPB8QH1PCK',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAGgPKF6UfXWtlCWh2X9330zJrJ9J0OuOw',
    appId: '1:634628631326:android:d539fa7b65947f4dc7370f',
    messagingSenderId: '634628631326',
    projectId: 'ecomerce-82283',
    storageBucket: 'ecomerce-82283.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBLUjLvFHSh09WzFmz-_PV385wDCv0Cjos',
    appId: '1:634628631326:ios:fc744ee950c316eec7370f',
    messagingSenderId: '634628631326',
    projectId: 'ecomerce-82283',
    storageBucket: 'ecomerce-82283.firebasestorage.app',
    iosBundleId: 'com.example.myPortfolioApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBSGTwdyUTQVt1tsEBgJMSDCVXSyDnWHpA',
    appId: '1:634628631326:web:726347d6021fba7dc7370f',
    messagingSenderId: '634628631326',
    projectId: 'ecomerce-82283',
    authDomain: 'ecomerce-82283.firebaseapp.com',
    storageBucket: 'ecomerce-82283.firebasestorage.app',
    measurementId: 'G-5T2KF0DQ4C',
  );
}
