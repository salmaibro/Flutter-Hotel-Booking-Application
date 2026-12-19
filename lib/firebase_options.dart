import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase is configured only for Android and Web.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBNQeiZ44aW3XBGKe36PXAmIWZVfgehDns',
    appId: '1:567044385727:android:ac2db506564cf68d410f0a',
    messagingSenderId: '567044385727',
    projectId: 'my-flutter-app-2e54f',
    storageBucket: 'my-flutter-app-2e54f.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCrgInDrdkGK-RTHgnoO8EtHpCocC0lGFQ',
    appId: '1:567044385727:web:ee806141830fa07c410f0a',
    messagingSenderId: '567044385727',
    projectId: 'my-flutter-app-2e54f',
    authDomain: 'my-flutter-app-2e54f.firebaseapp.com',
    storageBucket: 'my-flutter-app-2e54f.firebasestorage.app',
    measurementId: 'G-8SVE8NK18X',
  );
}
