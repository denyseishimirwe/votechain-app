import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../utils/user_profile_loader.dart';
import 'register_state.dart';

typedef CreateUserFn =
    Future<UserCredential> Function({
      required String email,
      required String password,
    });

typedef CreateUserDocFn =
    Future<void> Function({
      required String uid,
      required String fullName,
      required String email,
    });

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({
    this._auth,
    this._firestore,
    this.createUser,
    this.createUserDoc,
  }) : super(const RegisterInitial());

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;
  final CreateUserFn? createUser;
  final CreateUserDocFn? createUserDoc;

  static const int minPasswordLength = 6;

  /// Pure validation helper — unit-testable without Firebase.
  static String? validateRegistration({
    required String fullName,
    required String email,
    required String password,
  }) {
    if (fullName.trim().isEmpty) {
      return 'Full name cannot be empty';
    }
    if (email.trim().isEmpty) {
      return 'Email cannot be empty';
    }
    if (!isValidEmail(email)) {
      return 'Please enter a valid email address';
    }
    if (password.isEmpty) {
      return 'Password cannot be empty';
    }
    if (password.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }

  static bool isValidEmail(String email) {
    final pattern = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return pattern.hasMatch(email.trim());
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final validationError = validateRegistration(
      fullName: fullName,
      email: email,
      password: password,
    );
    if (validationError != null) {
      emit(RegisterFailure(validationError));
      return;
    }

    emit(const RegisterLoading());

    try {
      final createUserFn = createUser;
      final credential = createUserFn != null
          ? await createUserFn(email: email.trim(), password: password)
          : await (_auth ?? FirebaseAuth.instance)
                .createUserWithEmailAndPassword(
                  email: email.trim(),
                  password: password,
                );

      final uid = credential.user?.uid;
      if (uid == null) {
        emit(const RegisterFailure('Registration failed. Please try again.'));
        return;
      }

      final createUserDocFn = createUserDoc;
      final authUser =
          credential.user ?? (_auth ?? FirebaseAuth.instance).currentUser;
      if (createUserDocFn != null) {
        await createUserDocFn(
          uid: uid,
          fullName: fullName.trim(),
          email: email.trim(),
        );
      } else if (authUser != null) {
        await UserProfileLoader(
          auth: _auth,
          firestore: _firestore,
        ).ensureProfileExists(
          authUser,
          fullName: fullName.trim(),
          email: email.trim(),
        );
      } else {
        await (_firestore ?? FirebaseFirestore.instance)
            .collection('Users')
            .doc(uid)
            .set({'fullName': fullName.trim(), 'email': email.trim()});
      }

      emit(const RegisterSuccess());
    } on FirebaseAuthException catch (e) {
      emit(RegisterFailure(_mapAuthError(e)));
    } on FirebaseException catch (e) {
      emit(
        RegisterFailure(
          e.code == 'permission-denied'
              ? 'Could not save your profile. Check Firestore rules and try again.'
              : e.message ?? e.toString(),
        ),
      );
    } catch (e) {
      emit(RegisterFailure(e.toString()));
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists for this email';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'weak-password':
        return 'Password is too weak. Use at least $minPasswordLength characters';
      default:
        return e.message ?? 'Registration failed. Please try again.';
    }
  }
}
