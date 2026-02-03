import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/logger_service.dart';
import '../../domain/entities/user_entity.dart';

/// Repository for authentication operations
class AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get current user stream
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Get current Firebase user
  User? get currentFirebaseUser => _firebaseAuth.currentUser;

  /// Get current user ID
  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  /// Sign in with email and password
  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw AuthException.invalidCredentials();
      }

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(credential.user!.uid)
          .get();

      if (!userDoc.exists) {
        // Create user document if it doesn't exist
        final now = DateTime.now();
        final userData = {
          'email': credential.user!.email,
          'name': credential.user!.displayName ?? 'Usuário',
          'photoUrl': credential.user!.photoURL,
          'role': 'viewer',
          'isActive': true,
          'createdAt': Timestamp.fromDate(now),
          'lastLoginAt': Timestamp.fromDate(now),
        };

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(credential.user!.uid)
            .set(userData);

        return UserEntity(
          id: credential.user!.uid,
          email: credential.user!.email!,
          name: credential.user!.displayName ?? 'Usuário',
          photoUrl: credential.user!.photoURL,
          role: 'viewer',
          isActive: true,
          createdAt: now,
          lastLoginAt: now,
        );
      }

      // Update last login
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(credential.user!.uid)
          .update({
        'lastLoginAt': Timestamp.fromDate(DateTime.now()),
      });

      final user = UserEntity.fromFirestore(userDoc);

      // Check if user is active
      if (!user.isActive) {
        await _firebaseAuth.signOut();
        throw const AuthException(
          message: 'Esta conta foi desativada',
          code: 'account-disabled',
        );
      }

      LoggerService.info('User signed in: ${user.email}');
      return user;
    } on FirebaseAuthException catch (e) {
      LoggerService.error('Sign in failed', error: e);
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      if (e is AuthException) rethrow;
      LoggerService.error('Sign in failed', error: e);
      throw AuthException(
        message: 'Erro ao fazer login: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Register with email and password
  Future<UserEntity> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    String role = 'viewer',
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw const AuthException(
          message: 'Erro ao criar conta',
          code: 'create-user-failed',
        );
      }

      // Update display name
      await credential.user!.updateDisplayName(name);

      // Create user document in Firestore
      final now = DateTime.now();
      final user = UserEntity(
        id: credential.user!.uid,
        email: email.trim(),
        name: name,
        role: role,
        isActive: true,
        createdAt: now,
        lastLoginAt: now,
      );

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(credential.user!.uid)
          .set(user.toFirestore());

      // Create audit log
      await _createAuditLog(
        action: 'user_registered',
        userId: user.id,
        details: {'email': email, 'name': name},
      );

      LoggerService.info('User registered: ${user.email}');
      return user;
    } on FirebaseAuthException catch (e) {
      LoggerService.error('Registration failed', error: e);
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      if (e is AuthException) rethrow;
      LoggerService.error('Registration failed', error: e);
      throw AuthException(
        message: 'Erro ao criar conta: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      final userId = currentUserId;
      await _firebaseAuth.signOut();
      LoggerService.info('User signed out: $userId');
    } catch (e) {
      LoggerService.error('Sign out failed', error: e);
      throw AuthException(
        message: 'Erro ao fazer logout',
        originalError: e,
      );
    }
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      LoggerService.info('Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      LoggerService.error('Password reset failed', error: e);
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      LoggerService.error('Password reset failed', error: e);
      throw AuthException(
        message: 'Erro ao enviar email de recuperação',
        originalError: e,
      );
    }
  }

  /// Get current user entity
  Future<UserEntity?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      if (firebaseUser == null) return null;

      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) return null;

      return UserEntity.fromFirestore(userDoc);
    } catch (e) {
      LoggerService.error('Get current user failed', error: e);
      return null;
    }
  }

  /// Update user profile
  Future<UserEntity> updateProfile({
    required String name,
    String? photoUrl,
  }) async {
    try {
      final userId = currentUserId;
      if (userId == null) {
        throw AuthException.sessionExpired();
      }

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'name': name,
        'photoUrl': photoUrl,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });

      // Update Firebase Auth display name
      await _firebaseAuth.currentUser?.updateDisplayName(name);

      final userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      return UserEntity.fromFirestore(userDoc);
    } catch (e) {
      LoggerService.error('Update profile failed', error: e);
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
      final user = _firebaseAuth.currentUser;
      if (user == null || user.email == null) {
        throw AuthException.sessionExpired();
      }

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Update password
      await user.updatePassword(newPassword);

      // Create audit log
      await _createAuditLog(
        action: 'password_changed',
        userId: user.uid,
        details: {},
      );

      LoggerService.info('Password changed for user: ${user.email}');
    } on FirebaseAuthException catch (e) {
      LoggerService.error('Change password failed', error: e);
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      if (e is AuthException) rethrow;
      LoggerService.error('Change password failed', error: e);
      throw AuthException(
        message: 'Erro ao alterar senha',
        originalError: e,
      );
    }
  }

  /// Delete account
  Future<void> deleteAccount(String password) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null || user.email == null) {
        throw AuthException.sessionExpired();
      }

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
      await user.reauthenticateWithCredential(credential);

      // Delete user document
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .delete();

      // Delete Firebase Auth account
      await user.delete();

      LoggerService.info('Account deleted: ${user.email}');
    } on FirebaseAuthException catch (e) {
      LoggerService.error('Delete account failed', error: e);
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      if (e is AuthException) rethrow;
      LoggerService.error('Delete account failed', error: e);
      throw AuthException(
        message: 'Erro ao excluir conta',
        originalError: e,
      );
    }
  }

  /// Create audit log entry
  Future<void> _createAuditLog({
    required String action,
    required String userId,
    required Map<String, dynamic> details,
  }) async {
    try {
      await _firestore.collection(AppConstants.auditLogsCollection).add({
        'action': action,
        'userId': userId,
        'details': details,
        'timestamp': Timestamp.fromDate(DateTime.now()),
        'ipAddress': null, // Would need to get this from a service
        'userAgent': null,
      });
    } catch (e) {
      LoggerService.error('Failed to create audit log', error: e);
    }
  }
}
