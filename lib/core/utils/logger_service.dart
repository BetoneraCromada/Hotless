import 'package:logger/logger.dart';

/// Centralized logging service for the application
class LoggerService {
  LoggerService._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: Level.debug,
  );

  static final Logger _loggerNoStack = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    level: Level.debug,
  );

  /// Log debug message
  static void debug(String message, {dynamic error, StackTrace? stackTrace}) {
    _loggerNoStack.d(message, error: error, stackTrace: stackTrace);
  }

  /// Log info message
  static void info(String message, {dynamic error, StackTrace? stackTrace}) {
    _loggerNoStack.i(message, error: error, stackTrace: stackTrace);
  }

  /// Log warning message
  static void warning(String message, {dynamic error, StackTrace? stackTrace}) {
    _loggerNoStack.w(message, error: error, stackTrace: stackTrace);
  }

  /// Log error message
  static void error(String message, {dynamic error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Log fatal error message
  static void fatal(String message, {dynamic error, StackTrace? stackTrace}) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  /// Log with custom level
  static void log(
    Level level,
    String message, {
    dynamic error,
    StackTrace? stackTrace,
  }) {
    _logger.log(level, message, error: error, stackTrace: stackTrace);
  }
}
