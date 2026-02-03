/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Pousada Gabriel';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Sistema de Gerenciamento de Pousada';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String guestsCollection = 'guests';
  static const String roomsCollection = 'rooms';
  static const String reservationsCollection = 'reservations';
  static const String inventoryCollection = 'inventory';
  static const String inventoryMovementsCollection = 'inventory_movements';
  static const String auditLogsCollection = 'audit_logs';

  // Storage Paths
  static const String guestPhotosPath = 'guest_photos';
  static const String roomPhotosPath = 'room_photos';
  static const String documentsPath = 'documents';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Cache Duration
  static const Duration cacheDuration = Duration(hours: 1);
  static const Duration sessionTimeout = Duration(hours: 8);

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int maxNameLength = 100;
  static const int maxDescriptionLength = 500;
  static const int maxNotesLength = 1000;

  // Room Types
  static const List<String> roomTypes = [
    'Standard',
    'Superior',
    'Luxo',
    'Suite',
    'Suite Master',
    'Chalé',
  ];

  // Room Status
  static const List<String> roomStatus = [
    'available',      // Disponível
    'occupied',       // Ocupado
    'maintenance',    // Em manutenção
    'cleaning',       // Em limpeza
    'reserved',       // Reservado
  ];

  // Guest Document Types
  static const List<String> documentTypes = [
    'CPF',
    'RG',
    'CNH',
    'Passaporte',
    'Outro',
  ];

  // Payment Methods
  static const List<String> paymentMethods = [
    'Dinheiro',
    'Cartão de Crédito',
    'Cartão de Débito',
    'PIX',
    'Transferência Bancária',
    'Boleto',
  ];

  // Inventory Categories
  static const List<String> inventoryCategories = [
    'Limpeza',
    'Higiene',
    'Alimentação',
    'Bebidas',
    'Roupas de Cama',
    'Toalhas',
    'Manutenção',
    'Escritório',
    'Outros',
  ];

  // Inventory Movement Types
  static const List<String> movementTypes = [
    'entrada',    // Entry
    'saida',      // Exit
    'ajuste',     // Adjustment
    'perda',      // Loss
    'devolucao',  // Return
  ];

  // User Roles
  static const List<String> userRoles = [
    'admin',
    'manager',
    'receptionist',
    'housekeeper',
    'viewer',
  ];
}
