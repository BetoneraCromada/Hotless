import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../controllers/inventory_controller.dart';
import '../../domain/entities/inventory_entity.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inventoryAsync = ref.watch(inventoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Almoxarifado'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning_amber),
            tooltip: 'Itens com Estoque Baixo',
            onPressed: () => _showLowStockSheet(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SearchTextField(
                  controller: _searchController,
                  hint: 'Buscar por nome, código...',
                  onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                  onClear: () => setState(() => _searchQuery = ''),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('Todos', null),
                      const SizedBox(width: 8),
                      ...AppConstants.inventoryCategories.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _buildCategoryChip(cat, cat),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: inventoryAsync.when(
              data: (items) {
                var filtered = items;

                if (_searchQuery.isNotEmpty) {
                  filtered = filtered.where((i) =>
                      i.name.toLowerCase().contains(_searchQuery) ||
                      (i.sku?.toLowerCase().contains(_searchQuery) ?? false) ||
                      (i.barcode?.toLowerCase().contains(_searchQuery) ?? false)).toList();
                }

                if (_selectedCategory != null) {
                  filtered = filtered.where((i) => i.category == _selectedCategory).toList();
                }

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 64, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(height: 16),
                        Text(
                          items.isEmpty ? 'Nenhum item cadastrado' : 'Nenhum item encontrado',
                          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        if (items.isEmpty) ...[
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => context.push('/inventory/form'),
                            icon: const Icon(Icons.add),
                            label: const Text('Adicionar Item'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) => _InventoryCard(
                    item: filtered[index],
                    onTap: () => context.push('/inventory/${filtered[index].id}'),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, size: 64, color: theme.colorScheme.error),
                    const SizedBox(height: 16),
                    const Text('Erro ao carregar itens'),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(inventoryProvider),
                      child: const Text('Tentar Novamente'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/inventory/form'),
        icon: const Icon(Icons.add),
        label: const Text('Novo Item'),
      ),
    );
  }

  Widget _buildCategoryChip(String label, String? category) {
    final theme = Theme.of(context);
    final isSelected = _selectedCategory == category;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (value) => setState(() => _selectedCategory = value ? category : null),
      selectedColor: theme.colorScheme.primaryContainer,
    );
  }

  void _showLowStockSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final lowStockAsync = ref.watch(lowStockItemsProvider);

        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Text(
                      'Itens com Estoque Baixo',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: lowStockAsync.when(
                  data: (items) {
                    if (items.isEmpty) {
                      return const Center(child: Text('Todos os itens estão com estoque adequado!'));
                    }
                    return ListView.builder(
                      controller: scrollController,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: item.isOutOfStock
                                ? AppColors.error.withValues(alpha: 0.1)
                                : AppColors.warning.withValues(alpha: 0.1),
                            child: Icon(
                              item.isOutOfStock ? Icons.error : Icons.warning,
                              color: item.isOutOfStock ? AppColors.error : AppColors.warning,
                            ),
                          ),
                          title: Text(item.name),
                          subtitle: Text('${item.currentQuantity} ${item.unit} (Mín: ${item.minimumQuantity})'),
                          trailing: Chip(
                            label: Text(item.stockStatusDisplayName, style: const TextStyle(fontSize: 10)),
                            backgroundColor: item.isOutOfStock
                                ? AppColors.error.withValues(alpha: 0.1)
                                : AppColors.warning.withValues(alpha: 0.1),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            context.push('/inventory/${item.id}');
                          },
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Center(child: Text('Erro ao carregar itens')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InventoryCard extends StatelessWidget {
  final InventoryItemEntity item;
  final VoidCallback onTap;

  const _InventoryCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stockColor = AppColors.getInventoryLevelColor(item.currentQuantity, item.minimumQuantity);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: stockColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.inventory_2, color: stockColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(item.category, style: TextStyle(fontSize: 10, color: theme.colorScheme.onPrimaryContainer)),
                        ),
                        const SizedBox(width: 8),
                        if (item.sku != null)
                          Text('SKU: ${item.sku}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${item.currentQuantity}',
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: stockColor),
                  ),
                  Text(item.unit, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  if (item.isLowStock || item.isOutOfStock)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: stockColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.stockStatusDisplayName,
                        style: TextStyle(fontSize: 9, color: stockColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
