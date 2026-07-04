import 'dart:async';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_profile_mapper.dart';
import '../../../../core/services/logger_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl({required AuthRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Stream<UserProfile?> get authStateChanges {
    return _remoteDataSource.authStateChanges.map((model) {
      if (model == null) return null;
      return UserProfileMapper.toEntity(model);
    });
  }

  @override
  Future<Result<UserProfile, Failure>> signIn({required String email, required String password}) async {
    try {
      final model = await _remoteDataSource.signIn(email: email, password: password);
      if (model == null) {
        return const FailureResult(UnknownFailure('Giriş başarısız, kullanıcı bulunamadı.'));
      }
      final entity = UserProfileMapper.toEntity(model);
      return Success(entity);
    } on AuthException catch (e) {
      return FailureResult(_mapAuthException(e));
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e, stack) {
      LoggerService.e('Unexpected error during sign-in', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<UserProfile, Failure>> signUp({required String email, required String password}) async {
    try {
      final model = await _remoteDataSource.signUp(email: email, password: password);
      if (model == null) {
        return const FailureResult(UnknownFailure('Kayıt başarısız.'));
      }
      final entity = UserProfileMapper.toEntity(model);
      return Success(entity);
    } on AuthException catch (e) {
      return FailureResult(_mapAuthException(e));
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e, stack) {
      LoggerService.e('Unexpected error during sign-up', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void, Failure>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const Success(null);
    } on AuthException catch (e) {
      return FailureResult(_mapAuthException(e));
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e, stack) {
      LoggerService.e('Unexpected error during sign-out', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<UserProfile, Failure>> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return const FailureResult(UnknownFailure('Google ile giriş iptal edildi.'));
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final firebase_auth.AuthCredential credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final firebase_auth.UserCredential userCredential =
          await firebase_auth.FirebaseAuth.instance.signInWithCredential(credential);

      if (userCredential.user == null) {
        return const FailureResult(UnknownFailure('Giriş başarısız.'));
      }

      final now = DateTime.now();
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      UserProfile profile;
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        profile = UserProfile(
          uid: userCredential.user!.uid,
          username: data['username'] as String? ?? '',
          displayName: data['displayName'] as String? ?? userCredential.user!.displayName ?? '',
          avatarUrl: data['avatarUrl'] as String? ?? userCredential.user!.photoURL,
          city: data['city'] as String? ?? '',
          role: data['role'] as String? ?? 'user',
          emailVerified: userCredential.user!.emailVerified,
          bio: data['bio'] as String?,
          country: data['country'] as String?,
          createdAt: (data['createdAt'] != null ? (data['createdAt'] as dynamic).toDate() as DateTime : null) ?? now,
          updatedAt: (data['updatedAt'] != null ? (data['updatedAt'] as dynamic).toDate() as DateTime : null) ?? now,
        );
      } else {
        profile = UserProfile(
          uid: userCredential.user!.uid,
          username: '',
          displayName: userCredential.user!.displayName ?? '',
          avatarUrl: userCredential.user!.photoURL,
          city: '',
          role: 'user',
          emailVerified: userCredential.user!.emailVerified,
          createdAt: now,
          updatedAt: now,
        );
      }

      return Success(profile);
    } on firebase_auth.FirebaseAuthException catch (e) {
      return FailureResult(ServerFailure(e.message ?? 'Google ile giriş hatası.'));
    } catch (e, stack) {
      LoggerService.e('Error signing in with Google', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }


  @override
  Future<Result<UserProfile, Failure>> signInWithApple() async {
    return const FailureResult(UnknownFailure('Apple ile giriş native yapılandırma gerektirir.'));
  }

  @override
  Future<Result<void, Failure>> sendVerificationEmail() async {
    try {
      await _remoteDataSource.sendVerificationEmail();
      return const Success(null);
    } on AuthException catch (e) {
      return FailureResult(_mapAuthException(e));
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e, stack) {
      LoggerService.e('Unexpected error sending verification email', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void, Failure>> reloadUser() async {
    try {
      await _remoteDataSource.reloadUser();
      return const Success(null);
    } on AuthException catch (e) {
      return FailureResult(_mapAuthException(e));
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e, stack) {
      LoggerService.e('Unexpected error reloading user', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void, Failure>> completeProfile(UserProfile profile, {String? phoneNumber, bool? phoneVerified}) async {
    try {
      final model = UserProfileMapper.fromEntity(profile);
      await _remoteDataSource.completeProfile(model, phoneNumber: phoneNumber, phoneVerified: phoneVerified);
      return const Success(null);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e, stack) {
      LoggerService.e('Unexpected error completing profile', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  @override
  Future<Result<bool, Failure>> isUsernameUnique(String username) async {
    try {
      final isUnique = await _remoteDataSource.isUsernameUnique(username);
      return Success(isUnique);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e, stack) {
      LoggerService.e('Unexpected error checking username', e, stack);
      return const FailureResult(UnknownFailure());
    }
  }

  AuthFailure _mapAuthException(AuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return const InvalidCredentials();
      case 'network-request-failed':
        return const NetworkFailure();
      case 'too-many-requests':
        return const TooManyRequests();
      case 'email-already-in-use':
        return const InvalidCredentials('Bu e-posta adresi zaten kullanımda.');
      case 'weak-password':
        return const InvalidCredentials('Şifre çok zayıf.');
      case 'user-disabled':
        return const InvalidCredentials('Kullanıcı hesabı engellenmiş.');
      case 'operation-not-allowed':
        return const InvalidCredentials('Giriş yöntemi devre dışı bırakılmış.');
      default:
        return UnknownFailure(exception.message);
    }
  }
}
