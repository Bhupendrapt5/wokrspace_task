import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/data/models/app_user_model.dart';

@lazySingleton
class FirebaseAuthDatasource {
  FirebaseAuthDatasource({required this._firebaseAuth});

  final firebase.FirebaseAuth _firebaseAuth;

  FutureResult<AppUserModel> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Result.success(AppUserModel.fromFirebaseUser(credential.user!));
    } on firebase.FirebaseAuthException catch (e) {
      return Result.failure(_mapFirebaseAuthException(e));
    }
  }

  FutureResult<AppUserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Result.success(AppUserModel.fromFirebaseUser(credential.user!));
    } on firebase.FirebaseAuthException catch (e) {
      return Result.failure(_mapFirebaseAuthException(e));
    }
  }

  FutureResult<void> logout() async {
    try {
      await _firebaseAuth.signOut();
      return const Result.success(null);
    } on firebase.FirebaseAuthException catch (e) {
      return Result.failure(_mapFirebaseAuthException(e));
    }
  }

  Stream<AppUserModel?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(
        (firebase.User? user) =>
            user == null ? null : AppUserModel.fromFirebaseUser(user),
      );

  Failure _mapFirebaseAuthException(firebase.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
        return const Failure.auth('Incorrect email or password.');
      case 'email-already-in-use':
        return const Failure.auth('An account already exists for this email.');
      case 'weak-password':
        return const Failure.auth('Password is too weak.');
      case 'invalid-email':
        return const Failure.auth('That email address is invalid.');
      case 'user-disabled':
        return const Failure.auth('This account has been disabled.');
      case 'too-many-requests':
        return const Failure.auth('Too many attempts. Please try again later.');
      case 'network-request-failed':
        return const Failure.network('No internet connection.');
      default:
        return const Failure.auth('Something went wrong. Please try again.');
    }
  }
}
