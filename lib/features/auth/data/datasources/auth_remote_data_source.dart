import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_profile_model.dart';
import '../../../../core/services/logger_service.dart';

abstract class AuthRemoteDataSource {
  Stream<UserProfileModel?> get authStateChanges;
  
  Future<UserProfileModel?> signIn({required String email, required String password});
  
  Future<UserProfileModel?> signUp({required String email, required String password});
  
  Future<void> signOut();
  
  Future<void> sendVerificationEmail();
  
  Future<void> reloadUser();
  
  Future<void> completeProfile(UserProfileModel model, {String? phoneNumber, bool? phoneVerified});
  
  Future<bool> isUsernameUnique(String username);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<UserProfileModel?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        if (!doc.exists || doc.data() == null) {
          return UserProfileModel(
            uid: firebaseUser.uid,
            username: '',
            displayName: firebaseUser.displayName ?? '',
            avatarUrl: firebaseUser.photoURL,
            city: '',
            role: 'user',
            emailVerified: firebaseUser.emailVerified,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }
        return UserProfileModel.fromJson(doc.data()!).copyWith(
          emailVerified: firebaseUser.emailVerified,
        );
      } catch (e, stack) {
        LoggerService.e('Error mapping authStateChanges in DataSource', e, stack);
        return UserProfileModel(
          uid: firebaseUser.uid,
          username: '',
          displayName: firebaseUser.displayName ?? '',
          avatarUrl: firebaseUser.photoURL,
          city: '',
          role: 'user',
          emailVerified: firebaseUser.emailVerified,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
    });
  }

  @override
  Future<UserProfileModel?> signIn({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      if (credential.user == null) return null;
      return await _getUserProfileModel(credential.user!);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Giriş yapılamadı.', e.code);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<UserProfileModel?> signUp({required String email, required String password}) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (credential.user == null) return null;
      return await _getUserProfileModel(credential.user!);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Kayıt yapılamadı.', e.code);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Çıkış yapılamadı.', e.code);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> sendVerificationEmail() async {
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'E-posta doğrulama gönderilemedi.', e.code);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> reloadUser() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.reload();
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Kullanıcı verisi yenilenemedi.', e.code);
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> completeProfile(UserProfileModel model, {String? phoneNumber, bool? phoneVerified}) async {
    try {
      final json = model.toJson();
      if (phoneNumber != null) json['phoneNumber'] = phoneNumber;
      if (phoneVerified != null) json['phoneVerified'] = phoneVerified;
      await _firestore.collection('users').doc(model.uid).set(json);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Profil tamamlanırken veritabanı hatası oluştu.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<bool> isUsernameUnique(String username) async {
    try {
      final cleanUsername = username.toLowerCase().trim();
      final query = await _firestore
          .collection('users')
          .where('username', isEqualTo: cleanUsername)
          .limit(1)
          .get();
      return query.docs.isEmpty;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Kullanıcı adı kontrol edilirken veritabanı hatası oluştu.');
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  Future<UserProfileModel> _getUserProfileModel(firebase_auth.User firebaseUser) async {
    final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
    if (!doc.exists || doc.data() == null) {
      return UserProfileModel(
        uid: firebaseUser.uid,
        username: '',
        displayName: firebaseUser.displayName ?? '',
        avatarUrl: firebaseUser.photoURL,
        city: '',
        role: 'user',
        emailVerified: firebaseUser.emailVerified,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    return UserProfileModel.fromJson(doc.data()!).copyWith(
      emailVerified: firebaseUser.emailVerified,
    );
  }
}
