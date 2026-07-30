import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'login_state.dart';
import 'register_cubit.dart';

typedef SignInWithEmailFn =
    Future<UserCredential> Function({
      required String email,
      required String password,
    });

typedef SignInWithGoogleFn = Future<UserCredential> Function();

typedef EnsureUserDocFn =
    Future<void> Function({
      required String uid,
      required String fullName,
      required String email,
    });

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    this._auth,
    this._firestore,
    this._googleSignIn,
    this.signInWithEmail,
    this.signInWithGoogle,
    this.ensureUserDoc,
  }) : super(const LoginInitial());

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;
  final GoogleSignIn? _googleSignIn;
  final SignInWithEmailFn? signInWithEmail;
  final SignInWithGoogleFn? signInWithGoogle;
  final EnsureUserDocFn? ensureUserDoc;

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty) {
      emit(const LoginFailure('Email cannot be empty'));
      return;
    }
    if (password.isEmpty) {
      emit(const LoginFailure('Password cannot be empty'));
      return;
    }
    if (!RegisterCubit.isValidEmail(email)) {
      emit(const LoginFailure('Please enter a valid email address'));
      return;
    }

    emit(const LoginLoading());

    try {
      final signInWithEmailFn = signInWithEmail;
      if (signInWithEmailFn != null) {
        await signInWithEmailFn(email: email.trim(), password: password);
      } else {
        await (_auth ?? FirebaseAuth.instance).signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      }
      emit(const LoginSuccess());
    } on FirebaseAuthException catch (e) {
      emit(LoginFailure(_mapAuthError(e)));
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }

  Future<void> loginWithGoogle() async {
    emit(const LoginLoading());

    try {
      final signInWithGoogleFn = signInWithGoogle;
      final credential = signInWithGoogleFn != null
          ? await signInWithGoogleFn()
          : await _signInWithGoogleDefault();

      final user = credential.user;
      if (user == null) {
        emit(const LoginFailure('Google sign-in failed. Please try again.'));
        return;
      }

      final ensureUserDocFn = ensureUserDoc;
      if (ensureUserDocFn != null) {
        await ensureUserDocFn(
          uid: user.uid,
          fullName: user.displayName ?? '',
          email: user.email ?? '',
        );
      } else {
        await _ensureGoogleUserDoc(user);
      }

      emit(const LoginSuccess());
    } on FirebaseAuthException catch (e) {
      emit(LoginFailure(_mapAuthError(e)));
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }

  Future<UserCredential> _signInWithGoogleDefault() async {
    final googleSignIn = _googleSignIn ?? GoogleSignIn();
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: 'Google sign-in was cancelled',
      );
    }

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return (_auth ?? FirebaseAuth.instance).signInWithCredential(credential);
  }

  Future<void> _ensureGoogleUserDoc(User user) async {
    final docRef = (_firestore ?? FirebaseFirestore.instance)
        .collection('Users')
        .doc(user.uid);
    final doc = await docRef.get();
    if (doc.exists) return;

    await docRef.set({
      'fullName': user.displayName ?? '',
      'email': user.email ?? '',
    });
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found for this email';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'google-sign-in-cancelled':
        return 'Google sign-in was cancelled';
      default:
        return e.message ?? 'Login failed. Please try again.';
    }
  }
}
