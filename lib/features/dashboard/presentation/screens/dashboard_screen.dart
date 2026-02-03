import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';
import '../../../reservations/presentation/controllers/reservations_controller.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/today_guests_card.dart';
import '../widgets/room_status_overview.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;
    final size = MediaQuery.of(context).size;
    final isLargeScreen = size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, ${user?.name.split(' ').first ?? 'Usuário'}!',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              DateTime.now().formatWeekdayDate,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        toolbarHeight: 72,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notificações',
            onPressed: () {
              // TODO: Show notifications
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(roomsProvider);
          ref.invalidate(todayReservationsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Cards
              _buildStatsSection(context, ref, isLargeScreen),
              const SizedBox(height: 24),

              // Quick Actions
              _buildQuickActionsSection(context, isLargeScreen),
              const SizedBox(height: 24),

              // Main Content
              if (isLargeScreen)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          const TodayGuestsCard(),
                          const SizedBox(height: 16),
                          _buildRecentActivityCard(context),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: RoomStatusOverview(),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    const RoomStatusOverview(),
                    const SizedBox(height: 16),
                    const TodayGuestsCard(),
                    const SizedBox(height: 16),
                    _buildRecentActivityCard(context),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, WidgetRef ref, bool isLargeScreen) {
    final roomsAsync = ref.watch(roomsProvider);
    final todayReservationsAsync = ref.watch(todayReservationsProvider);

    return roomsAsync.when(
      data: (rooms) {
        final totalRooms = rooms.length;
        final occupiedRooms = rooms.where((r) => r.status == 'occupied').length;
        final availableRooms = rooms.where((r) => r.status == 'available').length;
        final occupancyRate = totalRooms > 0
            ? ((occupiedRooms / totalRooms) * 100).round()
            : 0;

        return todayReservationsAsync.when(
          data: (reservations) {
            final checkInsToday = reservations.where((r) => r.isToday && r.status == 'confirmed').length;
            final checkOutsToday = reservations.where((r) => r.isCheckOutToday && r.status == 'checked_in').length;

            final stats = [
              StatCardData(
                title: 'Taxa de Ocupação',
                value: '$occupancyRate%',
                icon: Icons.trending_up,
                color: AppColors.primaryBlue,
                subtitle: '$occupiedRooms de $totalRooms quartos',
              ),
              StatCardData(
                title: 'Check-ins Hoje',
                value: checkInsToday.toString(),
                icon: Icons.login,
                color: AppColors.success,
                subtitle: 'Aguardando chegada',
              ),
              StatCardData(
                title: 'Check-outs Hoje',
                value: checkOutsToday.toString(),
                icon: Icons.logout,
                color: AppColors.warning,
                subtitle: 'Saídas previstas',
              ),
              StatCardData(
                title: 'Quartos Disponíveis',
                value: availableRooms.toString(),
                icon: Icons.bed,
                color: AppColors.primaryTeal,
                subtitle: 'Prontos para ocupação',
              ),
            ];

            if (isLargeScreen) {
              return Row(
                children: stats
                    .map((stat) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: StatCard(data: stat),
                          ),
                        ))
                    .toList(),
              );
            }

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.5,
              children: stats.map((stat) => StatCard(data: stat)).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const SizedBox.shrink(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context, bool isLargeScreen) {
    final actions = [
      QuickActionData(
        title: 'Nova Reserva',
        icon: Icons.add_circle_outline,
        color: AppColors.primaryBlue,
        onTap: () => context.push('${RouteConstants.reservations}/form'),
      ),
      QuickActionData(
        title: 'Novo Hóspede',
        icon: Icons.person_add_outlined,
        color: AppColors.success,
        onTap: () => context.push('${RouteConstants.guests}/form'),
      ),
      QuickActionData(
        title: 'Check-in',
        icon: Icons.login,
        color: AppColors.primaryTeal,
        onTap: () => context.go(RouteConstants.reservations),
      ),
      QuickActionData(
        title: 'Check-out',
        icon: Icons.logout,
        color: AppColors.warning,
        onTap: () => context.go(RouteConstants.reservations),
      ),
    ];

    if (isLargeScreen) {
      return Row(
        children: actions
            .map((action) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: QuickActionCard(data: action),
                  ),
                ))
            .toList(),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) => SizedBox(
          width: 140,
          child: QuickActionCard(data: actions[index]),
        ),
      ),
    );
  }

  Widget _buildRecentActivityCard(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Atividade Recente',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Placeholder for activity list
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nenhuma atividade recente',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
