import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../controllers/reservations_controller.dart';
import '../../domain/entities/reservation_entity.dart';

class ReservationsScreen extends ConsumerStatefulWidget {
  const ReservationsScreen({super.key});

  @override
  ConsumerState<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends ConsumerState<ReservationsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservas'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Todas'),
            Tab(text: 'Hoje'),
            Tab(text: 'Pendentes'),
            Tab(text: 'Hospedados'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ReservationsList(filter: 'all'),
          _ReservationsList(filter: 'today'),
          _ReservationsList(filter: 'pending'),
          _ReservationsList(filter: 'checked_in'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/reservations/form'),
        icon: const Icon(Icons.add),
        label: const Text('Nova Reserva'),
      ),
    );
  }
}

class _ReservationsList extends ConsumerWidget {
  final String filter;

  const _ReservationsList({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final AsyncValue<List<ReservationEntity>> reservationsAsync;

    switch (filter) {
      case 'today':
        reservationsAsync = ref.watch(todayReservationsProvider);
        break;
      case 'pending':
        reservationsAsync = ref.watch(activeReservationsProvider).whenData(
          (list) => list.where((r) => r.status == 'pending' || r.status == 'confirmed').toList(),
        );
        break;
      case 'checked_in':
        reservationsAsync = ref.watch(activeReservationsProvider).whenData(
          (list) => list.where((r) => r.status == 'checked_in').toList(),
        );
        break;
      default:
        reservationsAsync = ref.watch(reservationsProvider);
    }

    return reservationsAsync.when(
      data: (reservations) {
        if (reservations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today_outlined, size: 64, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(height: 16),
                Text('Nenhuma reserva encontrada', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reservations.length,
          itemBuilder: (context, index) => _ReservationCard(
            reservation: reservations[index],
            onTap: () => context.push('/reservations/${reservations[index].id}'),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Erro ao carregar reservas')),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationEntity reservation;
  final VoidCallback onTap;

  const _ReservationCard({required this.reservation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color statusColor;
    switch (reservation.status) {
      case 'pending':
        statusColor = AppColors.warning;
        break;
      case 'confirmed':
        statusColor = AppColors.primaryBlue;
        break;
      case 'checked_in':
        statusColor = AppColors.success;
        break;
      case 'checked_out':
        statusColor = AppColors.neutral500;
        break;
      case 'cancelled':
        statusColor = AppColors.error;
        break;
      default:
        statusColor = AppColors.neutral500;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      reservation.guestName.isNotEmpty ? reservation.guestName[0].toUpperCase() : '?',
                      style: TextStyle(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(reservation.guestName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                        Text('${reservation.roomNumber} - ${reservation.roomName}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                    ),
                    child: Text(reservation.statusDisplayName, style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 11)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildInfoItem(context, Icons.login, 'Check-in', reservation.checkInDate.formatDate),
                  const SizedBox(width: 24),
                  _buildInfoItem(context, Icons.logout, 'Check-out', reservation.checkOutDate.formatDate),
                  const Spacer(),
                  _buildInfoItem(context, Icons.nights_stay, 'Noites', reservation.numberOfNights.toString()),
                  const SizedBox(width: 24),
                  _buildInfoItem(context, Icons.people, 'Hóspedes', reservation.numberOfGuests.toString()),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.attach_money, size: 16, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        'R\$ ${reservation.finalAmount.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                      ),
                    ],
                  ),
                  if (!reservation.isFullyPaid)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Pendente: R\$ ${reservation.remainingAmount.toStringAsFixed(2)}', style: TextStyle(fontSize: 10, color: AppColors.warning, fontWeight: FontWeight.w500)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
