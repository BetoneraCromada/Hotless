import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/form_validators.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/loading_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/inventory_controller.dart';
import '../../domain/entities/inventory_entity.dart';

class InventoryFormScreen extends ConsumerStatefulWidget {
  final String? itemId;

  const InventoryFormScreen({super.key, this.itemId});

  @override
  ConsumerState<InventoryFormScreen> createState() => _InventoryFormScreenState();
}

class _InventoryFormScreenState extends ConsumerState<InventoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditing = false;

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _unitController;
  late final TextEditingController _currentQuantityController;
  late final TextEditingController _minimumQuantityController;
  late final TextEditingController _unitCostController;
  late final TextEditingController _supplierController;
  late final TextEditingController _locationController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _skuController;
  late final TextEditingController _notesController;

  String _category = 'Limpeza';

  @override
  void initState() {
    super.initState();
    _isEditing = widget.itemId != null;
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _unitController = TextEditingController(text: 'unidade');
    _currentQuantityController = TextEditingController(text: '0');
    _minimumQuantityController = TextEditingController(text: '10');
    _unitCostController = TextEditingController();
    _supplierController = TextEditingController();
    _locationController = TextEditingController();
    _barcodeController = TextEditingController();
    _skuController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _unitController.dispose();
    _currentQuantityController.dispose();
    _minimumQuantityController.dispose();
    _unitCostController.dispose();
    _supplierController.dispose();
    _locationController.dispose();
    _barcodeController.dispose();
    _skuController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadItemData(InventoryItemEntity item) {
    _nameController.text = item.name;
    _descriptionController.text = item.description;
    _category = item.category;
    _unitController.text = item.unit;
    _currentQuantityController.text = item.currentQuantity.toString();
    _minimumQuantityController.text = item.minimumQuantity.toString();
    _unitCostController.text = item.unitCost?.toStringAsFixed(2) ?? '';
    _supplierController.text = item.supplier ?? '';
    _locationController.text = item.location ?? '';
    _barcodeController.text = item.barcode ?? '';
    _skuController.text = item.sku ?? '';
    _notesController.text = item.notes ?? '';
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserIdProvider)!;

      final item = InventoryItemEntity(
        id: widget.itemId ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        unit: _unitController.text.trim(),
        currentQuantity: int.parse(_currentQuantityController.text),
        minimumQuantity: int.parse(_minimumQuantityController.text),
        unitCost: _unitCostController.text.isNotEmpty
            ? double.parse(_unitCostController.text.replaceAll(',', '.'))
            : null,
        supplier: _supplierController.text.trim().isEmpty ? null : _supplierController.text.trim(),
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
        sku: _skuController.text.trim().isEmpty ? null : _skuController.text.trim(),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        createdBy: userId,
      );

      if (_isEditing) {
        await ref.read(inventoryControllerProvider.notifier).updateItem(item);
      } else {
        await ref.read(inventoryControllerProvider.notifier).createItem(item);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Item atualizado!' : 'Item cadastrado!'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isEditing) {
      final itemAsync = ref.watch(inventoryItemByIdProvider(widget.itemId!));
      itemAsync.whenData((item) {
        if (item != null && _nameController.text.isEmpty) _loadItemData(item);
      });
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar Item' : 'Novo Item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionTitle(theme, 'Informações Básicas', Icons.info),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _nameController,
              label: 'Nome *',
              prefixIcon: Icons.inventory_2,
              validator: (v) => FormValidators.required(v, 'Nome'),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Categoria', prefixIcon: Icon(Icons.category)),
              items: AppConstants.inventoryCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: _isLoading ? null : (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _descriptionController,
              label: 'Descrição',
              prefixIcon: Icons.description,
              maxLines: 2,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            _buildSectionTitle(theme, 'Estoque', Icons.inventory),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _unitController,
                    label: 'Unidade *',
                    hint: 'Ex: unidade, litro, kg',
                    validator: (v) => FormValidators.required(v, 'Unidade'),
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _currentQuantityController,
                    label: 'Quantidade Atual *',
                    keyboardType: TextInputType.number,
                    validator: FormValidators.nonNegativeNumber,
                    enabled: !_isLoading && !_isEditing,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _minimumQuantityController,
                    label: 'Quantidade Mínima *',
                    keyboardType: TextInputType.number,
                    validator: FormValidators.nonNegativeNumber,
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _unitCostController,
                    label: 'Custo Unitário',
                    hint: '0,00',
                    prefixIcon: Icons.attach_money,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _buildSectionTitle(theme, 'Identificação', Icons.qr_code),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _skuController,
                    label: 'SKU',
                    prefixIcon: Icons.tag,
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _barcodeController,
                    label: 'Código de Barras',
                    prefixIcon: Icons.qr_code,
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _locationController,
              label: 'Localização',
              hint: 'Ex: Prateleira A, Depósito 1',
              prefixIcon: Icons.location_on,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            _buildSectionTitle(theme, 'Fornecedor', Icons.business),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _supplierController,
              label: 'Fornecedor',
              prefixIcon: Icons.business,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _notesController,
              label: 'Observações',
              prefixIcon: Icons.notes,
              maxLines: 3,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 32),

            LoadingButton(
              onPressed: _handleSubmit,
              isLoading: _isLoading,
              text: _isEditing ? 'Salvar Alterações' : 'Cadastrar Item',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
      ],
    );
  }
}
