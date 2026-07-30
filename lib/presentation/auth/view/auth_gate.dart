import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../data/models/user_model.dart';
import '../../admin/view/admin_dashboard_page.dart';
import '../../auditor/view/auditor_home_page.dart';
import '../../voter/view/voter_home_page.dart';
import '../theme/auth_theme.dart';
import '../utils/user_profile_loader.dart';
import 'splash_page.dart';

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
            backgroundColor: AuthTheme.background,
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

class RoleRouter extends StatefulWidget {
  final String uid;

  const RoleRouter({super.key, required this.uid});

  @override
  State<RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<RoleRouter> {
  late Future<UserModel> _profileFuture;
  final _profileLoader = UserProfileLoader();

  @override
  void initState() {
    super.initState();
    _profileFuture = _profileLoader.loadProfile(widget.uid);
  }

  void _retry() {
    setState(() {
      _profileFuture = _profileLoader.loadProfile(widget.uid);
    });
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AuthTheme.background,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AuthTheme.background,
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AuthTheme.primary,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Could not load your profile',
                      style: AuthTheme.title.copyWith(fontSize: 20),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      friendlyFirestoreError(snapshot.error!),
                      style: AuthTheme.subtitle,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    AuthPrimaryButton(
                      onPressed: _retry,
                      child: const Text('Retry'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _signOut,
                      child: const Text('Sign out', style: AuthTheme.link),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final user = snapshot.data!;
        switch (user.role) {
          case 'admin':
            return const AdminDashboardPage();
          case 'auditor':
            return const AuditorHomePage();
          default:
            return const VoterHomePage();
        }
      },
    );
  }
}
