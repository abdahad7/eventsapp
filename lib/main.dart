import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventsapp/services/firestore_service.dart';
import 'package:eventsapp/services/navigation_service.dart';
import 'package:eventsapp/welcome/register.dart';
import 'package:eventsapp/welcome/login.dart';
import 'package:eventsapp/welcome/welcome.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // Import kIsWeb
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // WEB CONFIGURATION - Updated with your actual values
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAj_6SNKU1vJNi6WeNVJys4TGpcP0MdkfE",
        authDomain: "event-app-f3e81.firebaseapp.com",
        projectId: "event-app-f3e81",
        storageBucket: "event-app-f3e81.firebasestorage.app",
        messagingSenderId: "781749344404",
        appId: "1:781749344404:web:73c443f67d0d58d3313c81",
        measurementId: "G-382JDG6ZMM",
      ),
    );
  } else {
    // ANDROID/IOS CONFIGURATION
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
      routes: {
        "/Welcome": (context) => const Welcome(),
        "/login": (context) => const Login(),
        "/register": (context) => const Registerss()
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Welcome();
        }

        return FutureBuilder<DocumentSnapshot>(
          future: FirestoreService().getUser(snapshot.data!.uid),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (userSnapshot.hasData && userSnapshot.data!.exists) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                NavigationService().navigateToDashboard(context, userSnapshot.data!);
              });
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            } else {
              FirebaseAuth.instance.signOut();
              return const Welcome();
            }
          },
        );
      },
    );
  }
}
