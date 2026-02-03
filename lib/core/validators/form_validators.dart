/// Form validation utilities
class FormValidators {
  FormValidators._();

  /// Validates if the value is not empty
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null
          ? '$fieldName é obrigatório'
          : 'Campo obrigatório';
    }
    return null;
  }

  /// Validates email format
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'E-mail é obrigatório';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'E-mail inválido';
    }

    return null;
  }

  /// Validates password strength
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Senha é obrigatória';
    }

    if (value.length < 8) {
      return 'Senha deve ter pelo menos 8 caracteres';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Senha deve conter pelo menos uma letra maiúscula';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Senha deve conter pelo menos uma letra minúscula';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Senha deve conter pelo menos um número';
    }

    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Senha deve conter pelo menos um caractere especial';
    }

    return null;
  }

  /// Validates password confirmation
  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Confirmação de senha é obrigatória';
    }

    if (value != password) {
      return 'As senhas não conferem';
    }

    return null;
  }

  /// Validates CPF format
  static String? cpf(String? value) {
    if (value == null || value.isEmpty) {
      return 'CPF é obrigatório';
    }

    // Remove formatting
    final cpf = value.replaceAll(RegExp(r'[^\d]'), '');

    if (cpf.length != 11) {
      return 'CPF deve ter 11 dígitos';
    }

    // Check for known invalid CPFs
    if (RegExp(r'^(\d)\1{10}$').hasMatch(cpf)) {
      return 'CPF inválido';
    }

    // Validate first check digit
    var sum = 0;
    for (var i = 0; i < 9; i++) {
      sum += int.parse(cpf[i]) * (10 - i);
    }
    var remainder = (sum * 10) % 11;
    if (remainder == 10 || remainder == 11) remainder = 0;
    if (remainder != int.parse(cpf[9])) {
      return 'CPF inválido';
    }

    // Validate second check digit
    sum = 0;
    for (var i = 0; i < 10; i++) {
      sum += int.parse(cpf[i]) * (11 - i);
    }
    remainder = (sum * 10) % 11;
    if (remainder == 10 || remainder == 11) remainder = 0;
    if (remainder != int.parse(cpf[10])) {
      return 'CPF inválido';
    }

    return null;
  }

  /// Validates phone number
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Telefone é obrigatório';
    }

    // Remove formatting
    final phone = value.replaceAll(RegExp(r'[^\d]'), '');

    if (phone.length < 10 || phone.length > 11) {
      return 'Telefone inválido';
    }

    return null;
  }

  /// Validates phone number (optional)
  static String? phoneOptional(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    return phone(value);
  }

  /// Validates minimum length
  static String? minLength(String? value, int min, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length < min) {
      return fieldName != null
          ? '$fieldName deve ter pelo menos $min caracteres'
          : 'Mínimo de $min caracteres';
    }

    return null;
  }

  /// Validates maximum length
  static String? maxLength(String? value, int max, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length > max) {
      return fieldName != null
          ? '$fieldName deve ter no máximo $max caracteres'
          : 'Máximo de $max caracteres';
    }

    return null;
  }

  /// Validates if value is a positive number
  static String? positiveNumber(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return fieldName != null
          ? '$fieldName é obrigatório'
          : 'Campo obrigatório';
    }

    final number = double.tryParse(value);
    if (number == null) {
      return 'Valor inválido';
    }

    if (number <= 0) {
      return 'Valor deve ser maior que zero';
    }

    return null;
  }

  /// Validates if value is a non-negative number
  static String? nonNegativeNumber(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return fieldName != null
          ? '$fieldName é obrigatório'
          : 'Campo obrigatório';
    }

    final number = double.tryParse(value);
    if (number == null) {
      return 'Valor inválido';
    }

    if (number < 0) {
      return 'Valor não pode ser negativo';
    }

    return null;
  }

  /// Validates if value is an integer
  static String? integer(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return fieldName != null
          ? '$fieldName é obrigatório'
          : 'Campo obrigatório';
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Valor deve ser um número inteiro';
    }

    return null;
  }

  /// Validates date is not in the past
  static String? futureDate(DateTime? value, [String? fieldName]) {
    if (value == null) {
      return fieldName != null
          ? '$fieldName é obrigatório'
          : 'Data é obrigatória';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(value.year, value.month, value.day);

    if (date.isBefore(today)) {
      return 'Data não pode ser no passado';
    }

    return null;
  }

  /// Validates date range
  static String? dateRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) {
      return 'Datas são obrigatórias';
    }

    if (end.isBefore(start)) {
      return 'Data final deve ser após a data inicial';
    }

    return null;
  }

  /// Combines multiple validators
  static String? combine(
    String? value,
    List<String? Function(String?)> validators,
  ) {
    for (final validator in validators) {
      final result = validator(value);
      if (result != null) {
        return result;
      }
    }
    return null;
  }
}
