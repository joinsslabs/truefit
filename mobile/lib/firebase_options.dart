// Generated Firebase configuration for Luzige Fit (project: luzige-fit-couture).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAr0gaNqj4LFs-gg0DfLNn-ZaWM9EDahyA',
    appId: '1:718621617868:web:2bd5073d8ac7e8b101dc69',
    messagingSenderId: '718621617868',
    projectId: 'luzige-fit-couture',
    authDomain: 'luzige-fit-couture.firebaseapp.com',
    storageBucket: 'luzige-fit-couture.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD6GBmzkVRcOO8KMLbIvuew8GV4ZQC58Ig',
    appId: '1:718621617868:android:e532e2b17d13c28401dc69',
    messagingSenderId: '718621617868',
    projectId: 'luzige-fit-couture',
    storageBucket: 'luzige-fit-couture.firebasestorage.app',
  );
}
