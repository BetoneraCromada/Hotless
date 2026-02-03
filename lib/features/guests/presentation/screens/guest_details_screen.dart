import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../controllers/guests_controller.dart';
import '../../../reservations/presentation/controllers/reservations_controller.dart';

class GuestDetailsScreen extends ConsumerWidget {
  final String guestId;

  const GuestDetailsScreen({
    super.key,
    required this.guestId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final guestAsync = ref.watch(guestByIdProvider(guestId));
    final reservationsAsync = ref.watch(reservationsByGuestProvider(guestId));

    return Scaffold(
      body: guestAsync.when(
        data: (guest) {
          if (guest == null) {
            return const Center(child: Text('Hóspede não encontrado'));
          }

          return CustomScrollView(
            slivers: [
              // App Bar with guest info
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: guest.isVip
                          ? AppColors.warmGradient
                          : AppColors.primaryGradient,
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            child: Text(
                              guest.initials,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: guest.isVip
                                    ? AppColors.accentGold
                                    : AppColors.primaryBlue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                guest.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (guest.isVip) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${guest.totalStays} estadias',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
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
                    onPressed: () => context.push('/guests/form?id=$guestId'),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (value) {
                      switch (value) {
                        case 'vip':
                          ref.read(guestControllerProvider.notifier)
                              .toggleVipStatus(guestId, !guest.isVip);
                          break;
                        case 'blacklist':
                          _showBlacklistDialog(context, ref, guest.isBlacklisted);
                          break;
                        case 'delete':
                          _showDeleteDialog(context, ref);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'vip',
                        child: Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: guest.isVip ? AppColors.accentGold : null,
                            ),
                            const SizedBox(width: 12),
                            Text(guest.isVip ? 'Remover VIP' : 'Marcar como VIP'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'blacklist',
                        child: Row(
                          children: [
                            Icon(
                              Icons.block,
                              color: guest.isBlacklisted ? AppColors.error : null,
                            ),
                            const SizedBox(width: 12),
                            Text(guest.isBlacklisted
                                ? 'Remover da Lista Negra'
                                : 'Adicionar à Lista Negra'),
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
                            Text(
                              'Excluir Hóspede',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Warning if blacklisted
                    if (guest.isBlacklisted) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning, color: AppColors.error),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hóspede na Lista Negra',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.error,
                                    ),
                                  ),
                                  if (guest.blacklistReason != null)
                                    Text(
                                      guest.blacklistReason!,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Contact Info
                    _buildInfoCard(
                      context,
                      title: 'Contato',
                      icon: Icons.contact_phone,
                      children: [
                        _buildInfoRow(context, Icons.email, guest.email),
                        _buildInfoRow(context, Icons.phone, guest.phone),
                        if (guest.secondaryPhone != null)
                          _buildInfoRow(context, Icons.phone, guest.secondaryPhone!),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Document Info
                    _buildInfoCard(
                      context,
                      title: 'Documentação',
                      icon: Icons.badge,
                      children: [
                        _buildInfoRow(context, Icons.badge, guest.formattedDocument),
                        if (guest.birthDate != null)
                          _buildInfoRow(
                            context,
                            Icons.cake,
                            guest.birthDate!.formatDate,
                          ),
                        if (guest.nationality != null)
                          _buildInfoRow(context, Icons.flag, guest.nationality!),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Address
                    if (guest.address != null) ...[
                      _buildInfoCard(
                        context,
                        title: 'Endereço',
                        icon: Icons.home,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(guest.address!.formatted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Professional Info
                    if (guest.occupation != null || guest.company != null)
                      _buildInfoCard(
                        context,
                        title: 'Informações Profissionais',
                        icon: Icons.work,
                        children: [
                          if (guest.occupation != null)
                            _buildInfoRow(context, Icons.work, guest.occupation!),
                          if (guest.company != null)
                            _buildInfoRow(context, Icons.business, guest.company!),
                        ],
                      ),
                    const SizedBox(height: 16),

                    // Notes
                    if (guest.notes != null) ...[
                      _buildInfoCard(
                        context,
                        title: 'Observações',
                        icon: Icons.notes,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(guest.notes!),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Reservations History
                    _buildInfoCard(
                      context,
                      title: 'Histórico de Reservas',
                      icon: Icons.history,
                      children: [
                        reservationsAsync.when(
                          data: (reservations) {
                            if (reservations.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('Nenhuma reserva encontrada'),
                              );
                            }

                            return Column(
                              children: reservations.take(5).map((reservation) {
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.bed,
                                      color: theme.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  title: Text(reservation.roomName),
                                  subtitle: Text(
                                    '${reservation.checkInDate.formatDate} - ${reservation.checkOutDate.formatDate}',
                                  ),
                                  trailing: Chip(
                                    label: Text(
                                      reservation.statusDisplayName,
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  ),
                                  onTap: () => context.push('/reservations/${reservation.id}'),
                                );
                              }).toList(),
                            );
                          },
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          error: (_, __) => const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('Erro ao carregar reservas'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 64, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text('Erro ao carregar hóspede'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(guestByIdProvider(guestId)),
                child: const Text('Tentar Novamente'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/reservations/form?guestId=$guestId'),
        icon: const Icon(Icons.add),
        label: const Text('Nova Reserva'),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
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
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  void _showBlacklistDialog(BuildContext context, WidgetRef ref, bool isBlacklisted) {
    if (isBlacklisted) {
      ref.read(guestControllerProvider.notifier).removeFromBlacklist(guestId);
      return;
    }

    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar à Lista Negra'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Motivo',
            hintText: 'Descreva o motivo...',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(guestControllerProvider.notifier).addToBlacklist(
                guestId,
                reasonController.text,
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Hóspede'),
        content: const Text(
          'Tem certeza que deseja excluir este hóspede? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(guestControllerProvider.notifier).deleteGuest(guestId);
                if (context.mounted) {
                  context.pop();
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro: ${e.toString()}')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
