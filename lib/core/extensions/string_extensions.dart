/// String extension methods
extension StringExtensions on String {
  /// Capitalizes the first letter of the string
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes the first letter of each word
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Removes all whitespace from the string
  String get removeWhitespace {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Checks if the string is a valid email
  bool get isValidEmail {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(this);
  }

  /// Checks if the string is a valid CPF
  bool get isValidCPF {
    final cpf = replaceAll(RegExp(r'[^\d]'), '');
    if (cpf.length != 11) return false;
    if (RegExp(r'^(\d)\1{10}$').hasMatch(cpf)) return false;

    var sum = 0;
    for (var i = 0; i < 9; i++) {
      sum += int.parse(cpf[i]) * (10 - i);
    }
    var remainder = (sum * 10) % 11;
    if (remainder == 10 || remainder == 11) remainder = 0;
    if (remainder != int.parse(cpf[9])) return false;

    sum = 0;
    for (var i = 0; i < 10; i++) {
      sum += int.parse(cpf[i]) * (11 - i);
    }
    remainder = (sum * 10) % 11;
    if (remainder == 10 || remainder == 11) remainder = 0;
    if (remainder != int.parse(cpf[10])) return false;

    return true;
  }

  /// Checks if the string is a valid phone number
  bool get isValidPhone {
    final phone = replaceAll(RegExp(r'[^\d]'), '');
    return phone.length >= 10 && phone.length <= 11;
  }

  /// Formats the string as a CPF
  String get formatAsCPF {
    final cpf = replaceAll(RegExp(r'[^\d]'), '');
    if (cpf.length != 11) return this;
    return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9)}';
  }

  /// Formats the string as a phone number
  String get formatAsPhone {
    final phone = replaceAll(RegExp(r'[^\d]'), '');
    if (phone.length == 10) {
      return '(${phone.substring(0, 2)}) ${phone.substring(2, 6)}-${phone.substring(6)}';
    } else if (phone.length == 11) {
      return '(${phone.substring(0, 2)}) ${phone.substring(2, 7)}-${phone.substring(7)}';
    }
    return this;
  }

  /// Truncates the string to a specified length
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Removes diacritics (accents) from the string
  String get removeDiacritics {
    const withDiacritics = 'àáâãäåèéêëìíîïòóôõöùúûüýÿñçÀÁÂÃÄÅÈÉÊËÌÍÎÏÒÓÔÕÖÙÚÛÜÝŸÑÇ';
    const withoutDiacritics = 'aaaaaaeeeeiiiiooooouuuuyynçAAAAAAAAEEEEIIIIOOOOOUUUUYYNC';

    var result = this;
    for (var i = 0; i < withDiacritics.length; i++) {
      result = result.replaceAll(withDiacritics[i], withoutDiacritics[i]);
    }
    return result;
  }

  /// Converts the string to a URL-friendly slug
  String get toSlug {
    return removeDiacritics
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .trim();
  }

  /// Extracts only digits from the string
  String get digitsOnly {
    return replaceAll(RegExp(r'[^\d]'), '');
  }

  /// Checks if the string contains only letters
  bool get isAlphabetic {
    return RegExp(r'^[a-zA-ZàáâãäåèéêëìíîïòóôõöùúûüýÿñçÀÁÂÃÄÅÈÉÊËÌÍÎÏÒÓÔÕÖÙÚÛÜÝŸÑÇ\s]+$')
        .hasMatch(this);
  }

  /// Checks if the string contains only digits
  bool get isNumeric {
    return RegExp(r'^[0-9]+$').hasMatch(this);
  }

  /// Returns null if the string is empty, otherwise returns the string
  String? get nullIfEmpty {
    return isEmpty ? null : this;
  }
}

/// Nullable string extension methods
extension NullableStringExtensions on String? {
  /// Returns true if the string is null or empty
  bool get isNullOrEmpty {
    return this == null || this!.isEmpty;
  }

  /// Returns true if the string is not null and not empty
  bool get isNotNullOrEmpty {
    return this != null && this!.isNotEmpty;
  }

  /// Returns the string or a default value if null or empty
  String orDefault(String defaultValue) {
    return isNullOrEmpty ? defaultValue : this!;
  }
}
