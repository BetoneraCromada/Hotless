import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../reservations/presentation/controllers/reservations_controller.dart';

class TodayGuestsCard extends ConsumerWidget {
  const TodayGuestsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final reservationsAsync = ref.watch(todayReservationsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.today,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hóspedes de Hoje',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/reservations'),
                  child: const Text('Ver Todos'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            reservationsAsync.when(
              data: (reservations) {
                final checkIns = reservations
                    .where((r) => r.isToday && r.status == 'confirmed')
                    .toList();
                final checkOuts = reservations
                    .where((r) => r.isCheckOutToday && r.status == 'checked_in')
                    .toList();
                final inHouse = reservations
                    .where((r) => r.status == 'checked_in')
                    .toList();

                if (checkIns.isEmpty && checkOuts.isEmpty && inHouse.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_available,
                            size: 48,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Nenhuma movimentação para hoje',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    if (checkIns.isNotEmpty) ...[
                      _buildSection(
                        context,
                        title: 'Chegadas (${checkIns.length})',
                        icon: Icons.login,
                        color: AppColors.success,
                        items: checkIns.take(3).map((r) => _GuestItem(
                              name: r.guestName,
                              room: '${r.roomNumber} - ${r.roomName}',
                              time: r.checkInDate.formatTime,
                              status: 'Aguardando',
                              statusColor: AppColors.warning,
                              onTap: () => context.push('/reservations/${r.id}'),
                            )).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (checkOuts.isNotEmpty) ...[
                      _buildSection(
                        context,
                        title: 'Saídas (${checkOuts.length})',
                        icon: Icons.logout,
                        color: AppColors.warning,
                        items: checkOuts.take(3).map((r) => _GuestItem(
                              name: r.guestName,
                              room: '${r.roomNumber} - ${r.roomName}',
                              time: r.checkOutDate.formatTime,
                              status: 'Hospedado',
                              statusColor: AppColors.primaryBlue,
                              onTap: () => context.push('/reservations/${r.id}'),
                            )).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (inHouse.isNotEmpty) ...[
                      _buildSection(
                        context,
                        title: 'Hospedados (${inHouse.length})',
                        icon: Icons.hotel,
                        color: AppColors.primaryBlue,
                        items: inHouse.take(3).map((r) => _GuestItem(
                              name: r.guestName,
                              room: '${r.roomNumber} - ${r.roomName}',
                              time: 'Saída: ${r.checkOutDate.formatDate}',
                              status: 'Em estadia',
                              statusColor: AppColors.primaryTeal,
                              onTap: () => context.push('/reservations/${r.id}'),
                            )).toList(),
                      ),
                    ],
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Erro ao carregar dados',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required List<_GuestItem> items,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...items,
      ],
    );
  }
}

class _GuestItem extends StatelessWidget {
  final String name;
  final String room;
  final String time;
  final String status;
  final Color statusColor;
  final VoidCallback onTap;

  const _GuestItem({
    required this.name,
    required this.room,
    required this.time,
    required this.status,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    room,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
