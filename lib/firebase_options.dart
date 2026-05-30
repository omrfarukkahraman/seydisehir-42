
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    if (Platform.isAndroid) {
      return android;
    }
    if (Platform.isIOS) {
      return ios;
    }

    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAW6vshQkF7HEbX49u-f9c0a-gAEw5t3KM",
    appId: "1:99060379116:web:b4d2b95c6c454eb98ae4c9",
    messagingSenderId: "99060379116",
    projectId: "seydisehir42-38d2f",
    authDomain: "seydisehir42-38d2f.firebaseapp.com",
    storageBucket: "seydisehir42-38d2f.firebasestorage.app",
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyAW6vshQkF7HEbX49u-f9c0a-gAEw5t3KM",
    appId: "1:99060379116:web:b4d2b95c6c454eb98ae4c9",
    messagingSenderId: "99060379116",
    projectId: "seydisehir42-38d2f",
    storageBucket: "seydisehir42-38d2f.firebasestorage.app",
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyAW6vshQkF7HEbX49u-f9c0a-gAEw5t3KM",
    appId: "1:99060379116:web:b4d2b95c6c454eb98ae4c9",
    messagingSenderId: "99060379116",
    projectId: "seydisehir42-38d2f",
    storageBucket: "seydisehir42-38d2f.firebasestorage.app",
    iosBundleId: "BURAYA",
  );
}
