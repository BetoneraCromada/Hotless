import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/form_validators.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/loading_button.dart';
import '../controllers/rooms_controller.dart';
import '../../domain/entities/room_entity.dart';

class RoomFormScreen extends ConsumerStatefulWidget {
  final String? roomId;

  const RoomFormScreen({super.key, this.roomId});

  @override
  ConsumerState<RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends ConsumerState<RoomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditing = false;

  late final TextEditingController _numberController;
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _dailyRateController;
  late final TextEditingController _floorController;
  late final TextEditingController _capacityController;
  late final TextEditingController _bedsController;
  late final TextEditingController _notesController;

  String _type = 'Standard';
  bool _hasAirConditioning = true;
  bool _hasWifi = true;
  bool _hasTv = true;
  bool _hasMinibar = false;
  bool _hasSafe = false;
  bool _hasBalcony = false;
  bool _hasSeaView = false;
  bool _isAccessible = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.roomId != null;
    _numberController = TextEditingController();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _dailyRateController = TextEditingController();
    _floorController = TextEditingController(text: '1');
    _capacityController = TextEditingController(text: '2');
    _bedsController = TextEditingController(text: '1');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _dailyRateController.dispose();
    _floorController.dispose();
    _capacityController.dispose();
    _bedsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadRoomData(RoomEntity room) {
    _numberController.text = room.number;
    _nameController.text = room.name;
    _descriptionController.text = room.description ?? '';
    _dailyRateController.text = room.dailyRate.toStringAsFixed(2);
    _floorController.text = room.floor.toString();
    _capacityController.text = room.capacity.toString();
    _bedsController.text = room.beds.toString();
    _notesController.text = room.notes ?? '';
    _type = room.type;
    _hasAirConditioning = room.hasAirConditioning;
    _hasWifi = room.hasWifi;
    _hasTv = room.hasTv;
    _hasMinibar = room.hasMinibar;
    _hasSafe = room.hasSafe;
    _hasBalcony = room.hasBalcony;
    _hasSeaView = room.hasSeaView;
    _isAccessible = room.isAccessible;
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final room = RoomEntity(
        id: widget.roomId ?? '',
        number: _numberController.text.trim(),
        name: _nameController.text.trim(),
        type: _type,
        floor: int.parse(_floorController.text),
        capacity: int.parse(_capacityController.text),
        beds: int.parse(_bedsController.text),
        dailyRate: double.parse(_dailyRateController.text.replaceAll(',', '.')),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        hasAirConditioning: _hasAirConditioning,
        hasWifi: _hasWifi,
        hasTv: _hasTv,
        hasMinibar: _hasMinibar,
        hasSafe: _hasSafe,
        hasBalcony: _hasBalcony,
        hasSeaView: _hasSeaView,
        isAccessible: _isAccessible,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (_isEditing) {
        await ref.read(roomControllerProvider.notifier).updateRoom(room);
      } else {
        await ref.read(roomControllerProvider.notifier).createRoom(room);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Quarto atualizado com sucesso!'
                  : 'Quarto cadastrado com sucesso!',
            ),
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
          SnackBar(
            content: Text('Erro: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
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
      final roomAsync = ref.watch(roomByIdProvider(widget.roomId!));
      roomAsync.whenData((room) {
        if (room != null && _numberController.text.isEmpty) {
          _loadRoomData(room);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Quarto' : 'Novo Quarto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Basic Info
            _buildSectionTitle(theme, 'Informações Básicas', Icons.info),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _numberController,
                    label: 'Número *',
                    hint: 'Ex: 101',
                    prefixIcon: Icons.tag,
                    validator: (v) => FormValidators.required(v, 'Número'),
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: CustomTextField(
                    controller: _nameController,
                    label: 'Nome *',
                    hint: 'Ex: Suíte Vista Mar',
                    prefixIcon: Icons.bed,
                    validator: (v) => FormValidators.required(v, 'Nome'),
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Tipo de Quarto',
                prefixIcon: Icon(Icons.category),
              ),
              items: AppConstants.roomTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: _isLoading ? null : (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _floorController,
                    label: 'Andar *',
                    prefixIcon: Icons.layers,
                    keyboardType: TextInputType.number,
                    validator: FormValidators.integer,
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _capacityController,
                    label: 'Capacidade *',
                    prefixIcon: Icons.people,
                    keyboardType: TextInputType.number,
                    validator: FormValidators.integer,
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _bedsController,
                    label: 'Camas *',
                    prefixIcon: Icons.single_bed,
                    keyboardType: TextInputType.number,
                    validator: FormValidators.integer,
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _dailyRateController,
              label: 'Diária (R\$) *',
              hint: '0,00',
              prefixIcon: Icons.attach_money,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: FormValidators.positiveNumber,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _descriptionController,
              label: 'Descrição',
              hint: 'Descrição do quarto...',
              prefixIcon: Icons.description,
              maxLines: 3,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            // Amenities
            _buildSectionTitle(theme, 'Comodidades', Icons.star),
            const SizedBox(height: 16),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildAmenityChip('Ar Condicionado', Icons.ac_unit, _hasAirConditioning, (v) => setState(() => _hasAirConditioning = v)),
                _buildAmenityChip('Wi-Fi', Icons.wifi, _hasWifi, (v) => setState(() => _hasWifi = v)),
                _buildAmenityChip('TV', Icons.tv, _hasTv, (v) => setState(() => _hasTv = v)),
                _buildAmenityChip('Frigobar', Icons.kitchen, _hasMinibar, (v) => setState(() => _hasMinibar = v)),
                _buildAmenityChip('Cofre', Icons.lock, _hasSafe, (v) => setState(() => _hasSafe = v)),
                _buildAmenityChip('Varanda', Icons.balcony, _hasBalcony, (v) => setState(() => _hasBalcony = v)),
                _buildAmenityChip('Vista Mar', Icons.waves, _hasSeaView, (v) => setState(() => _hasSeaView = v)),
                _buildAmenityChip('Acessível', Icons.accessible, _isAccessible, (v) => setState(() => _isAccessible = v)),
              ],
            ),
            const SizedBox(height: 24),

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
              text: _isEditing ? 'Salvar Alterações' : 'Cadastrar Quarto',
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
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildAmenityChip(String label, IconData icon, bool selected, Function(bool) onChanged) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: _isLoading ? null : onChanged,
    );
  }
}
