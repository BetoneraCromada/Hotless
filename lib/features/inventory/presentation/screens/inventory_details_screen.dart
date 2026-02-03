import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../controllers/inventory_controller.dart';

class InventoryDetailsScreen extends ConsumerStatefulWidget {
  final String itemId;

  const InventoryDetailsScreen({super.key, required this.itemId});

  @override
  ConsumerState<InventoryDetailsScreen> createState() => _InventoryDetailsScreenState();
}

class _InventoryDetailsScreenState extends ConsumerState<InventoryDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final itemAsync = ref.watch(inventoryItemByIdProvider(widget.itemId));

    return Scaffold(
      body: itemAsync.when(
        data: (item) {
          if (item == null) return const Center(child: Text('Item não encontrado'));

          final stockColor = AppColors.getInventoryLevelColor(item.currentQuantity, item.minimumQuantity);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [stockColor, stockColor.withValues(alpha: 0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(Icons.inventory_2, size: 48, color: Colors.white),
                          const SizedBox(height: 8),
                          Text(item.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(item.category, style: const TextStyle(color: Colors.white)),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(icon: const Icon(Icons.edit, color: Colors.white), onPressed: () => context.push('/inventory/form?id=${widget.itemId}')),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (value) {
                      if (value == 'delete') _showDeleteDialog(context, ref);
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [Icon(Icons.delete, color: AppColors.error), const SizedBox(width: 12), Text('Excluir', style: TextStyle(color: AppColors.error))]),
                      ),
                    ],
                  ),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Stock Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStockInfo(context, 'Atual', item.currentQuantity.toString(), stockColor),
                                Container(width: 1, height: 40, color: theme.colorScheme.outlineVariant),
                                _buildStockInfo(context, 'Mínimo', item.minimumQuantity.toString(), theme.colorScheme.onSurfaceVariant),
                                Container(width: 1, height: 40, color: theme.colorScheme.outlineVariant),
                                _buildStockInfo(context, 'Unidade', item.unit, theme.colorScheme.onSurfaceVariant),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _showMovementDialog(context, ref, 'entrada'),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Entrada'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: item.currentQuantity > 0 ? () => _showMovementDialog(context, ref, 'saida') : null,
                                    icon: const Icon(Icons.remove),
                                    label: const Text('Saída'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _showAdjustDialog(context, ref, item.currentQuantity),
                                    icon: const Icon(Icons.tune),
                                    label: const Text('Ajustar'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Info Card
                    if (item.description.isNotEmpty || item.sku != null || item.barcode != null || item.location != null)
                      _buildInfoCard(context, 'Informações', Icons.info, [
                        if (item.description.isNotEmpty) _buildInfoRow(context, 'Descrição', item.description),
                        if (item.sku != null) _buildInfoRow(context, 'SKU', item.sku!),
                        if (item.barcode != null) _buildInfoRow(context, 'Código de Barras', item.barcode!),
                        if (item.location != null) _buildInfoRow(context, 'Localização', item.location!),
                        if (item.unitCost != null) _buildInfoRow(context, 'Custo Unitário', 'R\$ ${item.unitCost!.toStringAsFixed(2)}'),
                      ]),
                    const SizedBox(height: 16),

                    if (item.supplier != null)
                      _buildInfoCard(context, 'Fornecedor', Icons.business, [
                        _buildInfoRow(context, 'Nome', item.supplier!),
                        if (item.supplierContact != null) _buildInfoRow(context, 'Contato', item.supplierContact!),
                      ]),
                    const SizedBox(height: 16),

                    // Movements
                    _buildMovementsCard(context, ref),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Erro ao carregar item')),
      ),
    );
  }

  Widget _buildStockInfo(BuildContext context, String label, String value, Color color) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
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
            Row(children: [Icon(icon, color: theme.colorScheme.primary, size: 20), const SizedBox(width: 8), Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))]),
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
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 120, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
        Expanded(child: Text(value)),
      ]),
    );
  }

  Widget _buildMovementsCard(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final movementsAsync = ref.watch(itemMovementsProvider(widget.itemId));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(Icons.history, color: theme.colorScheme.primary, size: 20), const SizedBox(width: 8), Text('Movimentações', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))]),
            const SizedBox(height: 12),
            movementsAsync.when(
              data: (movements) {
                if (movements.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('Nenhuma movimentação'));
                return Column(
                  children: movements.take(10).map((m) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: m.isEntry ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                      child: Icon(m.isEntry ? Icons.add : Icons.remove, color: m.isEntry ? AppColors.success : AppColors.error, size: 20),
                    ),
                    title: Text('${m.typeDisplayName}: ${m.quantity}'),
                    subtitle: Text('${m.createdAt.formatDateTime} - ${m.createdByName}'),
                    trailing: Text('${m.previousQuantity} → ${m.newQuantity}', style: theme.textTheme.bodySmall),
                  )).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Erro ao carregar movimentações'),
            ),
          ],
        ),
      ),
    );
  }

  void _showMovementDialog(BuildContext context, WidgetRef ref, String type) {
    final quantityController = TextEditingController();
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(type == 'entrada' ? 'Entrada de Estoque' : 'Saída de Estoque'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: quantityController, decoration: const InputDecoration(labelText: 'Quantidade'), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            TextField(controller: reasonController, decoration: const InputDecoration(labelText: 'Motivo'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity <= 0) return;
              Navigator.pop(context);
              if (type == 'entrada') {
                await ref.read(inventoryControllerProvider.notifier).addStock(itemId: widget.itemId, quantity: quantity, reason: reasonController.text);
              } else {
                await ref.read(inventoryControllerProvider.notifier).removeStock(itemId: widget.itemId, quantity: quantity, reason: reasonController.text);
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showAdjustDialog(BuildContext context, WidgetRef ref, int currentQuantity) {
    final quantityController = TextEditingController(text: currentQuantity.toString());
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajustar Estoque'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: quantityController, decoration: const InputDecoration(labelText: 'Nova Quantidade'), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            TextField(controller: reasonController, decoration: const InputDecoration(labelText: 'Motivo *'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final quantity = int.tryParse(quantityController.text);
              if (quantity == null || quantity < 0 || reasonController.text.isEmpty) return;
              Navigator.pop(context);
              await ref.read(inventoryControllerProvider.notifier).adjustStock(itemId: widget.itemId, newQuantity: quantity, reason: reasonController.text);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Item'),
        content: const Text('Tem certeza que deseja excluir este item?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(inventoryControllerProvider.notifier).deleteItem(widget.itemId);
              if (context.mounted) context.pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
