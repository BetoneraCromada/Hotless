import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/route_constants.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/guests/presentation/screens/guests_screen.dart';
import '../../features/guests/presentation/screens/guest_form_screen.dart';
import '../../features/guests/presentation/screens/guest_details_screen.dart';
import '../../features/rooms/presentation/screens/rooms_screen.dart';
import '../../features/rooms/presentation/screens/room_form_screen.dart';
import '../../features/rooms/presentation/screens/room_details_screen.dart';
import '../../features/inventory/presentation/screens/inventory_screen.dart';
import '../../features/inventory/presentation/screens/inventory_form_screen.dart';
import '../../features/inventory/presentation/screens/inventory_details_screen.dart';
import '../../features/reservations/presentation/screens/reservations_screen.dart';
import '../../features/reservations/presentation/screens/reservation_form_screen.dart';
import '../../features/reservations/presentation/screens/reservation_details_screen.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../widgets/main_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteConstants.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final isAuthenticated = authState.value != null;
      final isAuthRoute = state.matchedLocation == RouteConstants.login ||
          state.matchedLocation == RouteConstants.forgotPassword ||
          state.matchedLocation == RouteConstants.splash;

      // Still loading, stay on splash
      if (isLoading) {
        return state.matchedLocation == RouteConstants.splash
            ? null
            : RouteConstants.splash;
      }

      // Not authenticated, redirect to login
      if (!isAuthenticated && !isAuthRoute) {
        return RouteConstants.login;
      }

      // Authenticated but on auth route, redirect to dashboard
      if (isAuthenticated && isAuthRoute) {
        return RouteConstants.dashboard;
      }

      return null;
    },
    routes: [
      // Splash Screen
      GoRoute(
        path: RouteConstants.splash,
        name: RouteConstants.splashName,
        builder: (context, state) => const SplashScreen(),
      ),

      // Login Screen
      GoRoute(
        path: RouteConstants.login,
        name: RouteConstants.loginName,
        builder: (context, state) => const LoginScreen(),
      ),

      // Forgot Password Screen
      GoRoute(
        path: RouteConstants.forgotPassword,
        name: RouteConstants.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // Main Shell Route with Navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          // Dashboard
          GoRoute(
            path: RouteConstants.dashboard,
            name: RouteConstants.dashboardName,
            pageBuilder: (context, state) => NoTransitionPage(
              child: const DashboardScreen(),
            ),
          ),

          // Guests Routes
          GoRoute(
            path: RouteConstants.guests,
            name: RouteConstants.guestsName,
            pageBuilder: (context, state) => NoTransitionPage(
              child: const GuestsScreen(),
            ),
            routes: [
              GoRoute(
                path: 'form',
                name: RouteConstants.guestFormName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final guestId = state.uri.queryParameters['id'];
                  return GuestFormScreen(guestId: guestId);
                },
              ),
              GoRoute(
                path: ':id',
                name: RouteConstants.guestDetailsName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final guestId = state.pathParameters['id']!;
                  return GuestDetailsScreen(guestId: guestId);
                },
              ),
            ],
          ),

          // Rooms Routes
          GoRoute(
            path: RouteConstants.rooms,
            name: RouteConstants.roomsName,
            pageBuilder: (context, state) => NoTransitionPage(
              child: const RoomsScreen(),
            ),
            routes: [
              GoRoute(
                path: 'form',
                name: RouteConstants.roomFormName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final roomId = state.uri.queryParameters['id'];
                  return RoomFormScreen(roomId: roomId);
                },
              ),
              GoRoute(
                path: ':id',
                name: RouteConstants.roomDetailsName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final roomId = state.pathParameters['id']!;
                  return RoomDetailsScreen(roomId: roomId);
                },
              ),
            ],
          ),

          // Reservations Routes
          GoRoute(
            path: RouteConstants.reservations,
            name: RouteConstants.reservationsName,
            pageBuilder: (context, state) => NoTransitionPage(
              child: const ReservationsScreen(),
            ),
            routes: [
              GoRoute(
                path: 'form',
                name: RouteConstants.reservationFormName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final reservationId = state.uri.queryParameters['id'];
                  final roomId = state.uri.queryParameters['roomId'];
                  return ReservationFormScreen(
                    reservationId: reservationId,
                    preSelectedRoomId: roomId,
                  );
                },
              ),
              GoRoute(
                path: ':id',
                name: RouteConstants.reservationDetailsName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final reservationId = state.pathParameters['id']!;
                  return ReservationDetailsScreen(reservationId: reservationId);
                },
              ),
            ],
          ),

          // Inventory Routes
          GoRoute(
            path: RouteConstants.inventory,
            name: RouteConstants.inventoryName,
            pageBuilder: (context, state) => NoTransitionPage(
              child: const InventoryScreen(),
            ),
            routes: [
              GoRoute(
                path: 'form',
                name: RouteConstants.inventoryFormName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final itemId = state.uri.queryParameters['id'];
                  return InventoryFormScreen(itemId: itemId);
                },
              ),
              GoRoute(
                path: ':id',
                name: RouteConstants.inventoryDetailsName,
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final itemId = state.pathParameters['id']!;
                  return InventoryDetailsScreen(itemId: itemId);
                },
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Página não encontrada',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.message ?? 'A página que você procura não existe.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(RouteConstants.dashboard),
              child: const Text('Voltar ao Início'),
            ),
          ],
        ),
      ),
    ),
  );
});
