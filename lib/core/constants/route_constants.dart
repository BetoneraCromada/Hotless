/// Route path constants for the application
class RouteConstants {
  RouteConstants._();

  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  // Main Routes
  static const String dashboard = '/dashboard';
  static const String profile = '/profile';
  static const String settings = '/settings';

  // Guest Routes
  static const String guests = '/guests';
  static const String guestDetails = '/guests/:id';
  static const String guestForm = '/guests/form';
  static const String guestEdit = '/guests/:id/edit';

  // Room Routes
  static const String rooms = '/rooms';
  static const String roomDetails = '/rooms/:id';
  static const String roomForm = '/rooms/form';
  static const String roomEdit = '/rooms/:id/edit';

  // Reservation Routes
  static const String reservations = '/reservations';
  static const String reservationDetails = '/reservations/:id';
  static const String reservationForm = '/reservations/form';
  static const String reservationEdit = '/reservations/:id/edit';
  static const String checkIn = '/reservations/:id/check-in';
  static const String checkOut = '/reservations/:id/check-out';

  // Inventory Routes
  static const String inventory = '/inventory';
  static const String inventoryDetails = '/inventory/:id';
  static const String inventoryForm = '/inventory/form';
  static const String inventoryEdit = '/inventory/:id/edit';
  static const String inventoryMovement = '/inventory/:id/movement';

  // Report Routes
  static const String reports = '/reports';
  static const String occupancyReport = '/reports/occupancy';
  static const String revenueReport = '/reports/revenue';
  static const String inventoryReport = '/reports/inventory';

  // Route Names
  static const String splashName = 'splash';
  static const String loginName = 'login';
  static const String forgotPasswordName = 'forgotPassword';
  static const String resetPasswordName = 'resetPassword';
  static const String dashboardName = 'dashboard';
  static const String profileName = 'profile';
  static const String settingsName = 'settings';
  static const String guestsName = 'guests';
  static const String guestDetailsName = 'guestDetails';
  static const String guestFormName = 'guestForm';
  static const String guestEditName = 'guestEdit';
  static const String roomsName = 'rooms';
  static const String roomDetailsName = 'roomDetails';
  static const String roomFormName = 'roomForm';
  static const String roomEditName = 'roomEdit';
  static const String reservationsName = 'reservations';
  static const String reservationDetailsName = 'reservationDetails';
  static const String reservationFormName = 'reservationForm';
  static const String reservationEditName = 'reservationEdit';
  static const String checkInName = 'checkIn';
  static const String checkOutName = 'checkOut';
  static const String inventoryName = 'inventory';
  static const String inventoryDetailsName = 'inventoryDetails';
  static const String inventoryFormName = 'inventoryForm';
  static const String inventoryEditName = 'inventoryEdit';
  static const String inventoryMovementName = 'inventoryMovement';
  static const String reportsName = 'reports';
  static const String occupancyReportName = 'occupancyReport';
  static const String revenueReportName = 'revenueReport';
  static const String inventoryReportName = 'inventoryReport';
}
