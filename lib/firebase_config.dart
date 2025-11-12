import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

const firebaseConfig = FirebaseOptions(
  apiKey: "AIzaSyCcz-DtXzVkX67xDPrFR0evzobtW1DDYtk",
  authDomain: "exameniiparcial-e4cff.firebaseapp.com",
  projectId: "exameniiparcial-e4cff",
  storageBucket: "exameniiparcial-e4cff.firebasestorage.app",
  messagingSenderId: "152473417233",
  appId: "1:152473417233:web:cde49c983608ac87dca3b0"
);

Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: firebaseConfig);
  if (kDebugMode) print('Firebase inicializado correctamente');
}
