import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/entities/user_entity.dart';

/// Provider for the auth repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

/// Provider for the current user stream
final authStateProvider = StreamProvider<UserEntity?>((ref) async* {
  final repository = ref.watch(authRepositoryProvider);

  await for (final firebaseUser in repository.authStateChanges) {
    if (firebaseUser == null) {
      yield null;
    } else {
      final user = await repository.getCurrentUser();
      yield user;
    }
  }
});

/// Auth controller state
class AuthState {
  final UserEntity? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    UserEntity? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  bool get isAuthenticated => user != null;
}

/// Auth controller provider
final authControllerProvider =
    AsyncNotifierProvider<AuthController, UserEntity?>(() {
  return AuthController();
});

/// Auth controller for managing authentication state
class AuthController extends AsyncNotifier<UserEntity?> {
  late AuthRepository _repository;

  @override
  Future<UserEntity?> build() async {
    _repository = ref.watch(authRepositoryProvider);

    // Listen to auth state changes
    ref.listen(authStateProvider, (previous, next) {
      next.whenData((user) {
        state = AsyncData(user);
      });
    });

    // Get initial user
    return _repository.getCurrentUser();
  }

  /// Sign in with email and password
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    try {
      final user = await _repository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = AsyncData(user);
    } on AuthException catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    } catch (e, st) {
      LoggerService.error('Sign in error', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Register a new user
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncLoading();

    try {
      final user = await _repository.registerWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
      );
      state = AsyncData(user);
    } on AuthException catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    } catch (e, st) {
      LoggerService.error('Register error', error: e, stackTrace: st);
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _repository.signOut();
      state = const AsyncData(null);
    } catch (e, st) {
      LoggerService.error('Sign out error', error: e, stackTrace: st);
      // Still set to null even if there's an error
      state = const AsyncData(null);
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _repository.sendPasswordResetEmail(email);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Erro ao enviar email de recuperação',
        originalError: e,
      );
    }
  }

  /// Update user profile
  Future<void> updateProfile({
    required String name,
    String? photoUrl,
  }) async {
    try {
      final user = await _repository.updateProfile(
        name: name,
        photoUrl: photoUrl,
      );
      state = AsyncData(user);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Erro ao atualizar perfil',
        originalError: e,
      );
    }
  }

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Erro ao alterar senha',
        originalError: e,
      );
    }
  }

  /// Get current user
  UserEntity? get currentUser => state.valueOrNull;

  /// Check if user has required role
  bool hasRole(String role) {
    final user = state.valueOrNull;
    if (user == null) return false;

    switch (role) {
      case 'admin':
        return user.isAdmin;
      case 'manager':
        return user.isManager;
      case 'receptionist':
        return user.isReceptionist;
      default:
        return true;
    }
  }
}

/// Provider for checking if user is authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.valueOrNull != null;
});

/// Provider for current user (non-nullable, throws if not authenticated)
final currentUserProvider = Provider<UserEntity>((ref) {
  final authState = ref.watch(authControllerProvider);
  final user = authState.valueOrNull;
  if (user == null) {
    throw AuthException.sessionExpired();
  }
  return user;
});

/// Provider for current user ID
final currentUserIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.valueOrNull?.id;
});
