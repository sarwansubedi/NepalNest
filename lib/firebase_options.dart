import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyC7KIDVEUSigeA8Ho6VVthvTrkj_xHQYuo",
    appId: "1:449577883876:android:a455c6ad4d8256b86cb4f1",
    messagingSenderId: "449577883876",
    projectId: "nepalnest-cf420",
    storageBucket: "nepalnest-cf420.firebasestorage.app",
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyBx1y2IpTrTM2NdQbbemqVqsstTf1u7emo",
    authDomain: "nepalnest-cf420.firebaseapp.com",
    projectId: "nepalnest-cf420",
    storageBucket: "nepalnest-cf420.firebasestorage.app",
    messagingSenderId: "449577883876",
    appId: "1:449577883876:web:54362782e9e774ae6cb4f1",
    measurementId: "G-8MPP4B6VLZ",
  );
}
