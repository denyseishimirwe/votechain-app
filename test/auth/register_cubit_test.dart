import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/presentation/auth/bloc/register_cubit.dart';
import 'package:votechain/presentation/auth/bloc/register_state.dart';

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'test-uid';
}

class _FakeUserCredential extends Fake implements UserCredential {
  @override
  User? get user => _FakeUser();
}

void main() {
  group('RegisterCubit', () {
    blocTest<RegisterCubit, RegisterState>(
      'emits failure on invalid email',
      build: () => RegisterCubit(),
      act: (cubit) => cubit.register(
        fullName: 'Test User',
        email: 'not-an-email',
        password: 'password1',
      ),
      expect: () => [
        const RegisterFailure('Please enter a valid email address'),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'emits loading then success on valid input',
      build: () => RegisterCubit(
        createUser: ({required String email, required String password}) async {
          return _FakeUserCredential();
        },
        createUserDoc:
            ({
              required String uid,
              required String fullName,
              required String email,
            }) async {},
      ),
      act: (cubit) => cubit.register(
        fullName: 'Test User',
        email: 'test@example.com',
        password: 'password1',
      ),
      expect: () => [const RegisterLoading(), const RegisterSuccess()],
    );
  });
}
