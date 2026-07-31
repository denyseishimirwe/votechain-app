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

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    this.signInWithEmail,
    this.signInWithGoogle,
  }) : _auth = auth,
       _googleSignIn = googleSignIn,
       super(const LoginInitial());

  final FirebaseAuth? _auth;
  final GoogleSignIn? _googleSignIn;
  final SignInWithEmailFn? signInWithEmail;
  final SignInWithGoogleFn? signInWithGoogle;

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

      // Profile loading happens in RoleRouter — login is Auth-only.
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

      // Profile loading happens in RoleRouter — login is Auth-only.
      emit(const LoginSuccess());
    } on FirebaseAuthException catch (e) {
      emit(LoginFailure(_mapAuthError(e)));
    } catch (e) {
      final raw = e.toString();
      if (raw.contains('ApiException: 10') || raw.contains('DEVELOPER_ERROR')) {
        emit(
          const LoginFailure(
            'Google Sign-In is misconfigured. Add this app\'s SHA-1 in '
            'Firebase Console → Project settings → Your apps → Android, '
            'then re-download google-services.json and rebuild.',
          ),
        );
        return;
      }
      if (raw.contains('ApiException: 12500')) {
        emit(
          const LoginFailure(
            'Google Sign-In failed on this device. Try another Google account '
            'or update Google Play services.',
          ),
        );
        return;
      }
      emit(LoginFailure(raw));
    }
  }

  Future<UserCredential> _signInWithGoogleDefault() async {
    // serverClientId = Web client ID from google-services.json (client_type: 3).
    // Required so Google returns an idToken that Firebase Auth can accept.
    final googleSignIn =
        _googleSignIn ??
        GoogleSignIn(
          scopes: const ['email', 'profile'],
          serverClientId:
              '76536530234-r296lql2n5hs7131idv1qmfn2jg3hi5o.apps.googleusercontent.com',
        );

    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: 'Google sign-in was cancelled',
      );
    }

    final googleAuth = await googleUser.authentication;
    if (googleAuth.idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message:
            'Google did not return an ID token. Add the Android SHA-1 '
            'fingerprint in Firebase Console, re-download google-services.json, '
            'and enable the Google provider under Authentication.',
      );
    }

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return (_auth ?? FirebaseAuth.instance).signInWithCredential(credential);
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
      case 'missing-id-token':
        return e.message ??
            'Google sign-in is not configured for this Android build.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using another sign-in method.';
      default:
        return e.message ?? 'Login failed. Please try again.';
    }
  }
}
