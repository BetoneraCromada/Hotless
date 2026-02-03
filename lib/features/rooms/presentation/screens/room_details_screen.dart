import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../controllers/rooms_controller.dart';
import '../../../reservations/presentation/controllers/reservations_controller.dart';

class RoomDetailsScreen extends ConsumerWidget {
  final String roomId;

  const RoomDetailsScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final roomAsync = ref.watch(roomByIdProvider(roomId));

    return Scaffold(
      body: roomAsync.when(
        data: (room) {
          if (room == null) {
            return const Center(child: Text('Quarto não encontrado'));
          }

          final statusColor = AppColors.getRoomStatusColor(room.status);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [statusColor, statusColor.withValues(alpha: 0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            room.number,
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            room.name,
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              room.statusDisplayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    onPressed: () => context.push('/rooms/form?id=$roomId'),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (value) => _handleMenuAction(context, ref, value, room.status),
                    itemBuilder: (context) => [
                      if (room.status == 'cleaning')
                        const PopupMenuItem(
                          value: 'cleaned',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: AppColors.success),
                              SizedBox(width: 12),
                              Text('Marcar como Limpo'),
                            ],
                          ),
                        ),
                      if (room.status == 'available')
                        const PopupMenuItem(
                          value: 'maintenance',
                          child: Row(
                            children: [
                              Icon(Icons.build, color: AppColors.warning),
                              SizedBox(width: 12),
                              Text('Colocar em Manutenção'),
                            ],
                          ),
                        ),
                      if (room.status == 'maintenance')
                        const PopupMenuItem(
                          value: 'available',
                          child: Row(
                            children: [
                              Icon(Icons.check, color: AppColors.success),
                              SizedBox(width: 12),
                              Text('Disponibilizar'),
                            ],
                          ),
                        ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: AppColors.error),
                            const SizedBox(width: 12),
                            Text('Excluir Quarto', style: TextStyle(color: AppColors.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Quick Info
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildQuickInfo(context, Icons.layers, 'Andar', room.floor.toString()),
                            _buildQuickInfo(context, Icons.people, 'Capacidade', '${room.capacity}'),
                            _buildQuickInfo(context, Icons.bed, 'Camas', '${room.beds}'),
                            _buildQuickInfo(context, Icons.attach_money, 'Diária', 'R\$ ${room.dailyRate.toStringAsFixed(0)}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Type & Info
                    _buildInfoCard(context, 'Informações', Icons.info, [
                      _buildInfoRow(context, 'Tipo', room.typeDisplayName),
                      if (room.description != null)
                        _buildInfoRow(context, 'Descrição', room.description!),
                      if (room.lastCleanedAt != null)
                        _buildInfoRow(context, 'Última Limpeza', room.lastCleanedAt!.formatDateTime),
                    ]),
                    const SizedBox(height: 16),

                    // Amenities
                    _buildInfoCard(context, 'Comodidades', Icons.star, [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (room.hasAirConditioning) _buildAmenityChip(context, 'Ar Condicionado', Icons.ac_unit),
                          if (room.hasWifi) _buildAmenityChip(context, 'Wi-Fi', Icons.wifi),
                          if (room.hasTv) _buildAmenityChip(context, 'TV', Icons.tv),
                          if (room.hasMinibar) _buildAmenityChip(context, 'Frigobar', Icons.kitchen),
                          if (room.hasSafe) _buildAmenityChip(context, 'Cofre', Icons.lock),
                          if (room.hasBalcony) _buildAmenityChip(context, 'Varanda', Icons.balcony),
                          if (room.hasSeaView) _buildAmenityChip(context, 'Vista Mar', Icons.waves),
                          if (room.isAccessible) _buildAmenityChip(context, 'Acessível', Icons.accessible),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // Reservations
                    _buildReservationsSection(context, ref),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Erro ao carregar quarto')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/reservations/form?roomId=$roomId'),
        icon: const Icon(Icons.add),
        label: const Text('Nova Reserva'),
      ),
    );
  }

  Widget _buildQuickInfo(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, String title, IconData icon, List<Widget> children) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildAmenityChip(BuildContext context, String label, IconData icon) {
    final theme = Theme.of(context);
    return Chip(
      avatar: Icon(icon, size: 16, color: theme.colorScheme.primary),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildReservationsSection(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final reservationsAsync = ref.watch(reservationsByRoomProvider(roomId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text('Reservas', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            reservationsAsync.when(
              data: (reservations) {
                if (reservations.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Nenhuma reserva encontrada'),
                  );
                }
                return Column(
                  children: reservations.take(5).map((r) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.guestName),
                    subtitle: Text('${r.checkInDate.formatDate} - ${r.checkOutDate.formatDate}'),
                    trailing: Chip(label: Text(r.statusDisplayName, style: const TextStyle(fontSize: 10))),
                    onTap: () => context.push('/reservations/${r.id}'),
                  )).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Erro ao carregar reservas'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMenuAction(BuildContext context, WidgetRef ref, String action, String currentStatus) async {
    switch (action) {
      case 'cleaned':
        await ref.read(roomControllerProvider.notifier).markRoomAsCleaned(roomId);
        break;
      case 'maintenance':
        await ref.read(roomControllerProvider.notifier).updateRoomStatus(roomId, 'maintenance');
        break;
      case 'available':
        await ref.read(roomControllerProvider.notifier).updateRoomStatus(roomId, 'available');
        break;
      case 'delete':
        _showDeleteDialog(context, ref);
        break;
    }
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Quarto'),
        content: const Text('Tem certeza que deseja excluir este quarto?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(roomControllerProvider.notifier).deleteRoom(roomId);
                if (context.mounted) context.pop();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
