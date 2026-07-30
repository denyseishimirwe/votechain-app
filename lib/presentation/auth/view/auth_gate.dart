import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../data/models/user_model.dart';
import '../../admin/view/admin_dashboard_page.dart';
import 'splash_page.dart';
import 'voter_placeholder_page.dart';

/// Listens to [FirebaseAuth.authStateChanges] and routes to the correct
/// module based on the user's Firestore role (defaults to voter).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return const SplashPage();
        }

        return RoleRouter(uid: user.uid);
      },
    );
  }
}

class RoleRouter extends StatelessWidget {
  final String uid;

  const RoleRouter({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance.collection('Users').doc(uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Failed to load profile: ${snapshot.error}'),
            ),
          );
        }

        final data = snapshot.data?.data();
        final user = UserModel.fromMap(uid, data ?? {});

        switch (user.role) {
          case 'admin':
            return const AdminDashboardPage();
          default:
            return const VoterPlaceholderPage();
        }
      },
    );
  }
}
