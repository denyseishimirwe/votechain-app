import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/models/user_model.dart';

/// Loads the signed-in user's Firestore profile, with token refresh and
/// retries to avoid permission-denied races right after login.
class UserProfileLoader {
  UserProfileLoader({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  static const _maxAttempts = 4;

  Future<UserModel> loadProfile(String uid) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid) {
      throw const UserProfileException(
        'You are not signed in. Please log in again.',
      );
    }

    Object? lastError;
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      try {
        await _waitForAuthReady(user);
        return await _fetchOrCreateProfile(user);
      } on FirebaseException catch (e) {
        lastError = e;
        if (e.code != 'permission-denied' || attempt == _maxAttempts - 1) {
          rethrow;
        }
        await Future<void>.delayed(Duration(milliseconds: 400 * (attempt + 1)));
      }
    }

    throw lastError ??
        const UserProfileException('Could not load your profile.');
  }

  Future<void> ensureProfileExists(
    User user, {
    String? fullName,
    String? email,
  }) async {
    await _waitForAuthReady(user);
    final docRef = _firestore.collection('Users').doc(user.uid);
    final doc = await docRef.get();
    if (doc.exists) return;

    await docRef.set({
      'fullName': fullName ?? user.displayName ?? '',
      'email': email ?? user.email ?? '',
    });
  }

  Future<UserModel> _fetchOrCreateProfile(User user) async {
    final docRef = _firestore.collection('Users').doc(user.uid);
    var doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
      });
      doc = await docRef.get();
    }

    return UserModel.fromMap(user.uid, doc.data() ?? {});
  }

  Future<void> _waitForAuthReady(User user) async {
    await user.reload();
    await user.getIdToken(true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
}

class UserProfileException implements Exception {
  final String message;

  const UserProfileException(this.message);

  @override
  String toString() => message;
}

String friendlyFirestoreError(Object error) {
  if (error is FirebaseException && error.code == 'permission-denied') {
    return 'Firestore denied access to your profile.\n\n'
        'Ask your team to confirm the published rules allow authenticated '
        'users to read/create Users/{uid} (capital U).';
  }
  return error.toString();
}
