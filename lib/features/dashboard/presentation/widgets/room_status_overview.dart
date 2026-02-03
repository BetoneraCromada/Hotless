import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';

class RoomStatusOverview extends ConsumerWidget {
  const RoomStatusOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final roomsAsync = ref.watch(roomsProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bed,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Status dos Quartos',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/rooms'),
                  child: const Text('Ver Todos'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            roomsAsync.when(
              data: (rooms) {
                if (rooms.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.bedroom_child_outlined,
                            size: 48,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Nenhum quarto cadastrado',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context.push('/rooms/form'),
                            icon: const Icon(Icons.add),
                            label: const Text('Adicionar Quarto'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final statusCounts = <String, int>{
                  'available': 0,
                  'occupied': 0,
                  'cleaning': 0,
                  'maintenance': 0,
                  'reserved': 0,
                };

                for (final room in rooms) {
                  statusCounts[room.status] =
                      (statusCounts[room.status] ?? 0) + 1;
                }

                return Column(
                  children: [
                    // Status Summary
                    Row(
                      children: [
                        _buildStatusChip(
                          context,
                          label: 'Disponível',
                          count: statusCounts['available'] ?? 0,
                          color: AppColors.roomAvailable,
                        ),
                        const SizedBox(width: 8),
                        _buildStatusChip(
                          context,
                          label: 'Ocupado',
                          count: statusCounts['occupied'] ?? 0,
                          color: AppColors.roomOccupied,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildStatusChip(
                          context,
                          label: 'Limpeza',
                          count: statusCounts['cleaning'] ?? 0,
                          color: AppColors.roomCleaning,
                        ),
                        const SizedBox(width: 8),
                        _buildStatusChip(
                          context,
                          label: 'Manutenção',
                          count: statusCounts['maintenance'] ?? 0,
                          color: AppColors.roomMaintenance,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Room Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      itemCount: rooms.length > 12 ? 12 : rooms.length,
                      itemBuilder: (context, index) {
                        final room = rooms[index];
                        return _buildRoomTile(context, room);
                      },
                    ),

                    if (rooms.length > 12) ...[
                      const SizedBox(height: 8),
                      Text(
                        '+${rooms.length - 12} quartos',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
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
                        'Erro ao carregar quartos',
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

  Widget _buildStatusChip(
    BuildContext context, {
    required String label,
    required int count,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              count.toString(),
              style: theme.textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomTile(BuildContext context, dynamic room) {
    final theme = Theme.of(context);
    final color = AppColors.getRoomStatusColor(room.status);

    return Tooltip(
      message: '${room.number} - ${room.name}\n${room.statusDisplayName}',
      child: InkWell(
        onTap: () => context.push('/rooms/${room.id}'),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: color.withValues(alpha: 0.5),
            ),
          ),
          child: Center(
            child: Text(
              room.number,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
