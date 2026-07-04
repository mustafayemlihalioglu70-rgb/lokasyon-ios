import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../data/repositories_impl/auth_repository_impl.dart';

part 'auth_providers.g.dart';

@riverpod
AuthRemoteDataSource authRemoteDataSource(AuthRemoteDataSourceRef ref) {
  return AuthRemoteDataSourceImpl();
}

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
  );
}

@riverpod
Stream<UserProfile?> authState(AuthStateRef ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  FutureOr<UserProfile?> build() {
    final stream = ref.watch(authRepositoryProvider).authStateChanges;
    final subscription = stream.listen((user) {
      state = AsyncValue.data(user);
    });
    ref.onDispose(() => subscription.cancel());
    
    final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      return null;
    }
    
    return UserProfile(
      uid: firebaseUser.uid,
      username: '',
      displayName: firebaseUser.displayName ?? '',
      city: '',
      role: 'user',
      emailVerified: firebaseUser.emailVerified,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    final result = await ref.read(authRepositoryProvider).signIn(
      email: email,
      password: password,
    );
    result.fold(
      onSuccess: (user) => state = AsyncValue.data(user),
      onFailure: (failure) => state = AsyncValue.error(failure, StackTrace.current),
    );
  }

  Future<void> loginWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await ref.read(authRepositoryProvider).signInWithGoogle();
    result.fold(
      onSuccess: (user) => state = AsyncValue.data(user),
      onFailure: (failure) => state = AsyncValue.error(failure, StackTrace.current),
    );
  }

  Future<void> register(String email, String password) async {
    state = const AsyncValue.loading();
    final result = await ref.read(authRepositoryProvider).signUp(
      email: email,
      password: password,
    );
    result.fold(
      onSuccess: (user) => state = AsyncValue.data(user),
      onFailure: (failure) => state = AsyncValue.error(failure, StackTrace.current),
    );
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    final result = await ref.read(authRepositoryProvider).signOut();
    result.fold(
      onSuccess: (_) => state = const AsyncValue.data(null),
      onFailure: (failure) => state = AsyncValue.error(failure, StackTrace.current),
    );
  }

  Future<void> completeProfile({
    required String username,
    required String displayName,
    required String city,
    String? phoneNumber,
    bool phoneVerified = false,
  }) async {
    final currentUser = state.value;
    if (currentUser == null) {
      state = AsyncValue.error(
        const UnknownFailure('Profil tamamlanamadı: Giriş yapmış kullanıcı bulunamadı.'),
        StackTrace.current,
      );
      return;
    }
    
    state = const AsyncValue.loading();
    final updatedProfile = currentUser.copyWith(
      username: username.toLowerCase().trim(),
      displayName: displayName.trim(),
      city: city.trim(),
      updatedAt: DateTime.now(),
    );
    
    final result = await ref.read(authRepositoryProvider).completeProfile(
      updatedProfile,
      phoneNumber: phoneNumber,
      phoneVerified: phoneVerified,
    );
    result.fold(
      onSuccess: (_) => state = AsyncValue.data(updatedProfile),
      onFailure: (failure) => state = AsyncValue.error(failure, StackTrace.current),
    );
  }
}
