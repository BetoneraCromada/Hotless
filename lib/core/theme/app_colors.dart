import 'package:flutter/material.dart';

/// Application color palette
class AppColors {
  AppColors._();

  // Primary Seed Color (used to generate Material 3 color scheme)
  static const Color primarySeed = Color(0xFF1A5F7A);

  // Brand Colors
  static const Color primaryBlue = Color(0xFF1A5F7A);
  static const Color primaryTeal = Color(0xFF159895);
  static const Color accentGold = Color(0xFFFFC857);
  static const Color accentCoral = Color(0xFFE76F51);

  // Status Colors
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFF57C00);
  static const Color warningLight = Color(0xFFFFB74D);
  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFE57373);
  static const Color info = Color(0xFF1565C0);
  static const Color infoLight = Color(0xFF64B5F6);

  // Room Status Colors
  static const Color roomAvailable = Color(0xFF4CAF50);
  static const Color roomOccupied = Color(0xFFF44336);
  static const Color roomMaintenance = Color(0xFFFF9800);
  static const Color roomCleaning = Color(0xFF2196F3);
  static const Color roomReserved = Color(0xFF9C27B0);

  // Neutral Colors
  static const Color neutral50 = Color(0xFFFAFAFA);
  static const Color neutral100 = Color(0xFFF5F5F5);
  static const Color neutral200 = Color(0xFFEEEEEE);
  static const Color neutral300 = Color(0xFFE0E0E0);
  static const Color neutral400 = Color(0xFFBDBDBD);
  static const Color neutral500 = Color(0xFF9E9E9E);
  static const Color neutral600 = Color(0xFF757575);
  static const Color neutral700 = Color(0xFF616161);
  static const Color neutral800 = Color(0xFF424242);
  static const Color neutral900 = Color(0xFF212121);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, primaryTeal],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentCoral, accentGold],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [success, successLight],
  );

  // Helper method to get room status color
  static Color getRoomStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
      case 'disponível':
        return roomAvailable;
      case 'occupied':
      case 'ocupado':
        return roomOccupied;
      case 'maintenance':
      case 'manutenção':
        return roomMaintenance;
      case 'cleaning':
      case 'limpeza':
        return roomCleaning;
      case 'reserved':
      case 'reservado':
        return roomReserved;
      default:
        return neutral500;
    }
  }

  // Helper method to get inventory level color
  static Color getInventoryLevelColor(int current, int minimum) {
    if (current <= 0) {
      return error;
    } else if (current <= minimum) {
      return warning;
    } else if (current <= minimum * 1.5) {
      return warningLight;
    } else {
      return success;
    }
  }
}
