import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../controllers/reservations_controller.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';

class ReservationDetailsScreen extends ConsumerWidget {
  final String reservationId;

  const ReservationDetailsScreen({super.key, required this.reservationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final reservationAsync = ref.watch(reservationByIdProvider(reservationId));

    return Scaffold(
      body: reservationAsync.when(
        data: (reservation) {
          if (reservation == null) return const Center(child: Text('Reserva não encontrada'));

          Color statusColor;
          switch (reservation.status) {
            case 'pending': statusColor = AppColors.warning; break;
            case 'confirmed': statusColor = AppColors.primaryBlue; break;
            case 'checked_in': statusColor = AppColors.success; break;
            case 'checked_out': statusColor = AppColors.neutral500; break;
            case 'cancelled': statusColor = AppColors.error; break;
            default: statusColor = AppColors.neutral500;
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [statusColor, statusColor.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.white,
                            child: Text(reservation.guestName.isNotEmpty ? reservation.guestName[0] : '?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: statusColor)),
                          ),
                          const SizedBox(height: 8),
                          Text(reservation.guestName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text('${reservation.roomNumber} - ${reservation.roomName}', style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                            child: Text(reservation.statusDisplayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(icon: const Icon(Icons.edit, color: Colors.white), onPressed: () => context.push('/reservations/form?id=$reservationId')),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (value) => _handleAction(context, ref, value, reservation.status),
                    itemBuilder: (context) => [
                      if (reservation.status == 'confirmed')
                        const PopupMenuItem(value: 'checkin', child: Row(children: [Icon(Icons.login, color: AppColors.success), SizedBox(width: 12), Text('Check-in')])),
                      if (reservation.status == 'checked_in')
                        const PopupMenuItem(value: 'checkout', child: Row(children: [Icon(Icons.logout, color: AppColors.warning), SizedBox(width: 12), Text('Check-out')])),
                      if (reservation.status == 'checked_in')
                        const PopupMenuItem(value: 'transfer', child: Row(children: [Icon(Icons.swap_horiz, color: AppColors.primaryBlue), SizedBox(width: 12), Text('Transferir Quarto')])),
                      if (reservation.status != 'checked_in' && reservation.status != 'checked_out' && reservation.status != 'cancelled')
                        PopupMenuItem(value: 'cancel', child: Row(children: [Icon(Icons.cancel, color: AppColors.error), const SizedBox(width: 12), Text('Cancelar', style: TextStyle(color: AppColors.error))])),
                    ],
                  ),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Action Buttons
                    if (reservation.status == 'confirmed')
                      ElevatedButton.icon(
                        onPressed: () => _handleAction(context, ref, 'checkin', reservation.status),
                        icon: const Icon(Icons.login),
                        label: const Text('Realizar Check-in'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, minimumSize: const Size.fromHeight(48)),
                      ),
                    if (reservation.status == 'checked_in')
                      ElevatedButton.icon(
                        onPressed: () => _handleAction(context, ref, 'checkout', reservation.status),
                        icon: const Icon(Icons.logout),
                        label: const Text('Realizar Check-out'),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning, minimumSize: const Size.fromHeight(48)),
                      ),
                    const SizedBox(height: 16),

                    // Period
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(child: _buildDateInfo(context, 'Check-in', reservation.checkInDate.formatDate, reservation.actualCheckInAt?.formatDateTime)),
                            Container(width: 1, height: 60, color: theme.colorScheme.outlineVariant),
                            Expanded(child: _buildDateInfo(context, 'Check-out', reservation.checkOutDate.formatDate, reservation.actualCheckOutAt?.formatDateTime)),
                            Container(width: 1, height: 60, color: theme.colorScheme.outlineVariant),
                            Expanded(child: Column(
                              children: [
                                Text('${reservation.numberOfNights}', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                                Text('noite${reservation.numberOfNights > 1 ? 's' : ''}', style: theme.textTheme.bodySmall),
                              ],
                            )),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Guests
                    _buildInfoCard(context, 'Hóspedes', Icons.people, [
                      _buildInfoRow(context, 'Total', '${reservation.numberOfGuests} pessoa${reservation.numberOfGuests > 1 ? 's' : ''}'),
                      _buildInfoRow(context, 'Adultos', '${reservation.numberOfAdults}'),
                      _buildInfoRow(context, 'Crianças', '${reservation.numberOfChildren}'),
                    ]),
                    const SizedBox(height: 16),

                    // Payment
                    _buildInfoCard(context, 'Pagamento', Icons.attach_money, [
                      _buildInfoRow(context, 'Diária', 'R\$ ${reservation.dailyRate.toStringAsFixed(2)}'),
                      _buildInfoRow(context, 'Total', 'R\$ ${reservation.totalAmount.toStringAsFixed(2)}'),
                      if (reservation.discount != null && reservation.discount! > 0)
                        _buildInfoRow(context, 'Desconto', '- R\$ ${reservation.discount!.toStringAsFixed(2)}'),
                      _buildInfoRow(context, 'Valor Final', 'R\$ ${reservation.finalAmount.toStringAsFixed(2)}'),
                      _buildInfoRow(context, 'Status', reservation.paymentStatusDisplayName),
                      if (reservation.remainingAmount > 0)
                        _buildInfoRow(context, 'Pendente', 'R\$ ${reservation.remainingAmount.toStringAsFixed(2)}', valueColor: AppColors.warning),
                    ]),
                    const SizedBox(height: 16),

                    // Info
                    _buildInfoCard(context, 'Informações', Icons.info, [
                      _buildInfoRow(context, 'Origem', reservation.sourceDisplayName),
                      if (reservation.specialRequests != null) _buildInfoRow(context, 'Pedidos Especiais', reservation.specialRequests!),
                      if (reservation.notes != null) _buildInfoRow(context, 'Observações', reservation.notes!),
                    ]),

                    if (reservation.isCancelled) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [Icon(Icons.cancel, color: AppColors.error), const SizedBox(width: 8), Text('Reserva Cancelada', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.error))]),
                            if (reservation.cancellationReason != null) ...[
                              const SizedBox(height: 8),
                              Text('Motivo: ${reservation.cancellationReason}'),
                            ],
                            if (reservation.cancelledAt != null)
                              Text('Data: ${reservation.cancelledAt!.formatDateTime}', style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Erro ao carregar reserva')),
      ),
    );
  }

  Widget _buildDateInfo(BuildContext context, String label, String planned, String? actual) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        Text(planned, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        if (actual != null) Text(actual, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.success)),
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
            Row(children: [Icon(icon, color: theme.colorScheme.primary, size: 20), const SizedBox(width: 8), Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))]),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, {Color? valueColor}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 120, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
        Expanded(child: Text(value, style: theme.textTheme.bodyMedium?.copyWith(color: valueColor))),
      ]),
    );
  }

  void _handleAction(BuildContext context, WidgetRef ref, String action, String currentStatus) async {
    switch (action) {
      case 'checkin':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Confirmar Check-in'),
            content: const Text('Deseja realizar o check-in deste hóspede?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
            ],
          ),
        );
        if (confirm == true) {
          await ref.read(reservationControllerProvider.notifier).checkIn(reservationId);
        }
        break;

      case 'checkout':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Confirmar Check-out'),
            content: const Text('Deseja realizar o check-out deste hóspede?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
              ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmar')),
            ],
          ),
        );
        if (confirm == true) {
          await ref.read(reservationControllerProvider.notifier).checkOut(reservationId);
        }
        break;

      case 'transfer':
        _showTransferDialog(context, ref);
        break;

      case 'cancel':
        _showCancelDialog(context, ref);
        break;
    }
  }

  void _showTransferDialog(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(availableRoomsProvider);

    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Transferir para outro quarto', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            roomsAsync.when(
              data: (rooms) {
                if (rooms.isEmpty) return const Text('Nenhum quarto disponível');
                return SizedBox(
                  height: 200,
                  child: ListView.builder(
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return ListTile(
                        title: Text('${room.number} - ${room.name}'),
                        subtitle: Text(room.typeDisplayName),
                        onTap: () async {
                          Navigator.pop(context);
                          await ref.read(reservationControllerProvider.notifier).transferRoom(reservationId, room.id);
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Erro ao carregar quartos'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Reserva'),
        content: TextField(controller: reasonController, decoration: const InputDecoration(labelText: 'Motivo do cancelamento'), maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Voltar')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(reservationControllerProvider.notifier).cancelReservation(reservationId, reasonController.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Cancelar Reserva'),
          ),
        ],
      ),
    );
  }
}
