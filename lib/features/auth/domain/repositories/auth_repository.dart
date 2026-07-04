import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';

abstract class AuthRepository {
  Stream<UserProfile?> get authStateChanges;
  
  Future<Result<UserProfile, Failure>> signIn({required String email, required String password});
  
  Future<Result<UserProfile, Failure>> signUp({required String email, required String password});
  
  Future<Result<void, Failure>> signOut();
  
  Future<Result<UserProfile, Failure>> signInWithGoogle();
  
  Future<Result<UserProfile, Failure>> signInWithApple();
  
  Future<Result<void, Failure>> sendVerificationEmail();
  
  Future<Result<void, Failure>> reloadUser();
  
  Future<Result<void, Failure>> completeProfile(UserProfile profile, {String? phoneNumber, bool? phoneVerified});
  
  Future<Result<bool, Failure>> isUsernameUnique(String username);
}
