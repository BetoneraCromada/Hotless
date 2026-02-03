/// Base exception class for the application
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() {
    return 'AppException: $message${code != null ? ' (Code: $code)' : ''}';
  }
}

/// Authentication related exceptions
class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory AuthException.invalidCredentials() {
    return const AuthException(
      message: 'E-mail ou senha inválidos',
      code: 'invalid-credentials',
    );
  }

  factory AuthException.userNotFound() {
    return const AuthException(
      message: 'Usuário não encontrado',
      code: 'user-not-found',
    );
  }

  factory AuthException.emailAlreadyInUse() {
    return const AuthException(
      message: 'Este e-mail já está em uso',
      code: 'email-already-in-use',
    );
  }

  factory AuthException.weakPassword() {
    return const AuthException(
      message: 'A senha é muito fraca',
      code: 'weak-password',
    );
  }

  factory AuthException.sessionExpired() {
    return const AuthException(
      message: 'Sessão expirada. Faça login novamente',
      code: 'session-expired',
    );
  }

  factory AuthException.unauthorized() {
    return const AuthException(
      message: 'Você não tem permissão para realizar esta ação',
      code: 'unauthorized',
    );
  }

  factory AuthException.fromFirebaseCode(String code) {
    switch (code) {
      case 'user-not-found':
        return AuthException.userNotFound();
      case 'wrong-password':
        return AuthException.invalidCredentials();
      case 'email-already-in-use':
        return AuthException.emailAlreadyInUse();
      case 'weak-password':
        return AuthException.weakPassword();
      case 'invalid-email':
        return const AuthException(
          message: 'E-mail inválido',
          code: 'invalid-email',
        );
      case 'user-disabled':
        return const AuthException(
          message: 'Esta conta foi desativada',
          code: 'user-disabled',
        );
      case 'too-many-requests':
        return const AuthException(
          message: 'Muitas tentativas. Tente novamente mais tarde',
          code: 'too-many-requests',
        );
      case 'operation-not-allowed':
        return const AuthException(
          message: 'Operação não permitida',
          code: 'operation-not-allowed',
        );
      case 'invalid-credential':
        return AuthException.invalidCredentials();
      default:
        return AuthException(
          message: 'Erro de autenticação: $code',
          code: code,
        );
    }
  }
}

/// Database related exceptions
class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory DatabaseException.notFound(String entity) {
    return DatabaseException(
      message: '$entity não encontrado(a)',
      code: 'not-found',
    );
  }

  factory DatabaseException.alreadyExists(String entity) {
    return DatabaseException(
      message: '$entity já existe',
      code: 'already-exists',
    );
  }

  factory DatabaseException.permissionDenied() {
    return const DatabaseException(
      message: 'Permissão negada',
      code: 'permission-denied',
    );
  }

  factory DatabaseException.quotaExceeded() {
    return const DatabaseException(
      message: 'Limite de armazenamento excedido',
      code: 'quota-exceeded',
    );
  }

  factory DatabaseException.fromFirebaseCode(String code) {
    switch (code) {
      case 'not-found':
        return const DatabaseException(
          message: 'Documento não encontrado',
          code: 'not-found',
        );
      case 'permission-denied':
        return DatabaseException.permissionDenied();
      case 'aborted':
        return const DatabaseException(
          message: 'Operação cancelada',
          code: 'aborted',
        );
      case 'already-exists':
        return const DatabaseException(
          message: 'Documento já existe',
          code: 'already-exists',
        );
      case 'resource-exhausted':
        return DatabaseException.quotaExceeded();
      case 'unavailable':
        return const DatabaseException(
          message: 'Serviço indisponível. Tente novamente',
          code: 'unavailable',
        );
      default:
        return DatabaseException(
          message: 'Erro no banco de dados: $code',
          code: code,
        );
    }
  }
}

/// Network related exceptions
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory NetworkException.noConnection() {
    return const NetworkException(
      message: 'Sem conexão com a internet',
      code: 'no-connection',
    );
  }

  factory NetworkException.timeout() {
    return const NetworkException(
      message: 'Tempo de conexão esgotado',
      code: 'timeout',
    );
  }

  factory NetworkException.serverError() {
    return const NetworkException(
      message: 'Erro no servidor. Tente novamente mais tarde',
      code: 'server-error',
    );
  }
}

/// Validation related exceptions
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException({
    required super.message,
    super.code,
    this.fieldErrors,
    super.originalError,
    super.stackTrace,
  });

  factory ValidationException.invalidField(String field, String message) {
    return ValidationException(
      message: message,
      code: 'invalid-field',
      fieldErrors: {field: message},
    );
  }

  factory ValidationException.requiredField(String field) {
    return ValidationException(
      message: 'Campo $field é obrigatório',
      code: 'required-field',
      fieldErrors: {field: 'Campo obrigatório'},
    );
  }
}

/// Business logic related exceptions
class BusinessException extends AppException {
  const BusinessException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory BusinessException.roomNotAvailable() {
    return const BusinessException(
      message: 'Quarto não está disponível para o período selecionado',
      code: 'room-not-available',
    );
  }

  factory BusinessException.insufficientStock(String item) {
    return BusinessException(
      message: 'Estoque insuficiente para $item',
      code: 'insufficient-stock',
    );
  }

  factory BusinessException.invalidDateRange() {
    return const BusinessException(
      message: 'Data de saída deve ser posterior à data de entrada',
      code: 'invalid-date-range',
    );
  }

  factory BusinessException.guestAlreadyCheckedIn() {
    return const BusinessException(
      message: 'Hóspede já realizou check-in',
      code: 'guest-already-checked-in',
    );
  }

  factory BusinessException.guestAlreadyCheckedOut() {
    return const BusinessException(
      message: 'Hóspede já realizou check-out',
      code: 'guest-already-checked-out',
    );
  }
}
