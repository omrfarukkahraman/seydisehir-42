// lib/features/auth/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../main/main_layout.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Yükleniyor
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Hata
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Hata: ${snapshot.error}')),
          );
        }

        final user = snapshot.data;

        // Kullanıcı yoksa → Login sayfası
        if (user == null) {
          return const LoginScreen();
        }

        // Kullanıcı varsa → Firestore’da kaydı yoksa oluştur
        createUserIfNotExists(user);

        // Ana layout
        return const MainLayout();
      },
    );
  }
}

// Firestore'da users/<uid> dokümanı yoksa default user oluşturur
Future<void> createUserIfNotExists(User user) async {
  final doc =
      FirebaseFirestore.instance.collection('users').doc(user.uid);

  final snapshot = await doc.get();

  if (!snapshot.exists) {
    await doc.set({
      'role': 'user',            // normal kullanıcı
      'businessId': null,        // işletme açınca dolduracağız
      'businessName': null,
      'couponQuota': 0,          // başlangıçta 0 kupon hakkı
      'totalSavings': 0,
      'usedCoupons': [],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
