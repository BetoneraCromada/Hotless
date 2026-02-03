import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/form_validators.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/loading_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../guests/presentation/controllers/guests_controller.dart';
import '../../../rooms/presentation/controllers/rooms_controller.dart';
import '../controllers/reservations_controller.dart';
import '../../domain/entities/reservation_entity.dart';

class ReservationFormScreen extends ConsumerStatefulWidget {
  final String? reservationId;
  final String? preSelectedRoomId;

  const ReservationFormScreen({super.key, this.reservationId, this.preSelectedRoomId});

  @override
  ConsumerState<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends ConsumerState<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditing = false;

  String? _selectedGuestId;
  String? _selectedGuestName;
  String? _selectedRoomId;
  String? _selectedRoomNumber;
  String? _selectedRoomName;
  double _dailyRate = 0;

  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 1));

  late final TextEditingController _adultsController;
  late final TextEditingController _childrenController;
  late final TextEditingController _dailyRateController;
  late final TextEditingController _discountController;
  late final TextEditingController _notesController;
  late final TextEditingController _specialRequestsController;

  String _source = 'direct';

  @override
  void initState() {
    super.initState();
    _isEditing = widget.reservationId != null;
    _adultsController = TextEditingController(text: '2');
    _childrenController = TextEditingController(text: '0');
    _dailyRateController = TextEditingController();
    _discountController = TextEditingController(text: '0');
    _notesController = TextEditingController();
    _specialRequestsController = TextEditingController();

    if (widget.preSelectedRoomId != null) {
      _selectedRoomId = widget.preSelectedRoomId;
    }
  }

  @override
  void dispose() {
    _adultsController.dispose();
    _childrenController.dispose();
    _dailyRateController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    _specialRequestsController.dispose();
    super.dispose();
  }

  int get _numberOfNights => _checkOutDate.difference(_checkInDate).inDays;
  int get _numberOfGuests => (int.tryParse(_adultsController.text) ?? 0) + (int.tryParse(_childrenController.text) ?? 0);
  double get _totalAmount => _dailyRate * _numberOfNights;
  double get _discount => double.tryParse(_discountController.text) ?? 0;
  double get _finalAmount => _totalAmount - _discount;

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGuestId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione um hóspede'), backgroundColor: AppColors.error));
      return;
    }
    if (_selectedRoomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione um quarto'), backgroundColor: AppColors.error));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserIdProvider)!;

      final reservation = ReservationEntity(
        id: widget.reservationId ?? '',
        guestId: _selectedGuestId!,
        guestName: _selectedGuestName!,
        roomId: _selectedRoomId!,
        roomNumber: _selectedRoomNumber!,
        roomName: _selectedRoomName!,
        checkInDate: _checkInDate,
        checkOutDate: _checkOutDate,
        status: 'confirmed',
        numberOfGuests: _numberOfGuests,
        numberOfAdults: int.parse(_adultsController.text),
        numberOfChildren: int.parse(_childrenController.text),
        dailyRate: _dailyRate,
        totalAmount: _totalAmount,
        discount: _discount > 0 ? _discount : null,
        paymentStatus: 'pending',
        specialRequests: _specialRequestsController.text.trim().isEmpty ? null : _specialRequestsController.text.trim(),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        source: _source,
        createdBy: userId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (_isEditing) {
        await ref.read(reservationControllerProvider.notifier).updateReservation(reservation);
      } else {
        await ref.read(reservationControllerProvider.notifier).createReservation(reservation);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEditing ? 'Reserva atualizada!' : 'Reserva criada!'), backgroundColor: AppColors.success),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message), backgroundColor: AppColors.error));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar Reserva' : 'Nova Reserva')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Guest Selection
            _buildSectionTitle(theme, 'Hóspede', Icons.person),
            const SizedBox(height: 16),
            _buildGuestSelector(context),
            const SizedBox(height: 24),

            // Room Selection
            _buildSectionTitle(theme, 'Quarto', Icons.bed),
            const SizedBox(height: 16),
            _buildRoomSelector(context),
            const SizedBox(height: 24),

            // Dates
            _buildSectionTitle(theme, 'Período', Icons.calendar_today),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildDateSelector(context, 'Check-in', _checkInDate, (date) => setState(() {
                  _checkInDate = date;
                  if (_checkOutDate.isBefore(_checkInDate) || _checkOutDate.isAtSameMomentAs(_checkInDate)) {
                    _checkOutDate = _checkInDate.add(const Duration(days: 1));
                  }
                }))),
                const SizedBox(width: 16),
                Expanded(child: _buildDateSelector(context, 'Check-out', _checkOutDate, (date) => setState(() => _checkOutDate = date), minDate: _checkInDate.add(const Duration(days: 1)))),
              ],
            ),
            const SizedBox(height: 8),
            Text('$_numberOfNights noite${_numberOfNights > 1 ? 's' : ''}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
            const SizedBox(height: 24),

            // Guests Count
            _buildSectionTitle(theme, 'Hóspedes', Icons.people),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _adultsController,
                    label: 'Adultos',
                    keyboardType: TextInputType.number,
                    validator: FormValidators.positiveNumber,
                    enabled: !_isLoading,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _childrenController,
                    label: 'Crianças',
                    keyboardType: TextInputType.number,
                    validator: FormValidators.nonNegativeNumber,
                    enabled: !_isLoading,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Pricing
            _buildSectionTitle(theme, 'Valores', Icons.attach_money),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _dailyRateController,
                    label: 'Diária (R\$)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    enabled: !_isLoading,
                    onChanged: (value) => setState(() => _dailyRate = double.tryParse(value.replaceAll(',', '.')) ?? 0),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _discountController,
                    label: 'Desconto (R\$)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    enabled: !_isLoading,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total:', style: theme.textTheme.titleMedium),
                    Text('R\$ ${_finalAmount.toStringAsFixed(2)}', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Source
            DropdownButtonFormField<String>(
              value: _source,
              decoration: const InputDecoration(labelText: 'Origem da Reserva', prefixIcon: Icon(Icons.source)),
              items: const [
                DropdownMenuItem(value: 'direct', child: Text('Direto')),
                DropdownMenuItem(value: 'phone', child: Text('Telefone')),
                DropdownMenuItem(value: 'walkin', child: Text('Walk-in')),
                DropdownMenuItem(value: 'booking', child: Text('Booking.com')),
                DropdownMenuItem(value: 'airbnb', child: Text('Airbnb')),
              ],
              onChanged: _isLoading ? null : (v) => setState(() => _source = v!),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _specialRequestsController,
              label: 'Pedidos Especiais',
              prefixIcon: Icons.star,
              maxLines: 2,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _notesController,
              label: 'Observações Internas',
              prefixIcon: Icons.notes,
              maxLines: 2,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 32),

            LoadingButton(
              onPressed: _handleSubmit,
              isLoading: _isLoading,
              text: _isEditing ? 'Salvar Alterações' : 'Criar Reserva',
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

  Widget _buildGuestSelector(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: _isLoading ? null : () => _showGuestPicker(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Selecionar Hóspede *',
          prefixIcon: const Icon(Icons.person),
          suffixIcon: const Icon(Icons.arrow_drop_down),
          errorText: null,
        ),
        child: Text(
          _selectedGuestName ?? 'Toque para selecionar',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: _selectedGuestName != null ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildRoomSelector(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: _isLoading ? null : () => _showRoomPicker(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Selecionar Quarto *',
          prefixIcon: const Icon(Icons.bed),
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          _selectedRoomId != null ? '$_selectedRoomNumber - $_selectedRoomName' : 'Toque para selecionar',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: _selectedRoomId != null ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context, String label, DateTime date, Function(DateTime) onChanged, {DateTime? minDate}) {
    return InkWell(
      onTap: _isLoading ? null : () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: minDate ?? DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.calendar_today)),
        child: Text(date.formatDate),
      ),
    );
  }

  void _showGuestPicker(BuildContext context) {
    final guestsAsync = ref.watch(guestsProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Selecionar Hóspede', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const Divider(),
            Expanded(
              child: guestsAsync.when(
                data: (guests) => ListView.builder(
                  controller: scrollController,
                  itemCount: guests.length,
                  itemBuilder: (context, index) {
                    final guest = guests[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text(guest.initials)),
                      title: Text(guest.name),
                      subtitle: Text(guest.email),
                      onTap: () {
                        setState(() {
                          _selectedGuestId = guest.id;
                          _selectedGuestName = guest.name;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Center(child: Text('Erro ao carregar hóspedes')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRoomPicker(BuildContext context) {
    final roomsAsync = ref.watch(availableRoomsProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Selecionar Quarto', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const Divider(),
            Expanded(
              child: roomsAsync.when(
                data: (rooms) {
                  if (rooms.isEmpty) {
                    return const Center(child: Text('Nenhum quarto disponível'));
                  }
                  return ListView.builder(
                    controller: scrollController,
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.roomAvailable.withValues(alpha: 0.2),
                          child: Text(room.number, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text(room.name),
                        subtitle: Text('${room.typeDisplayName} - ${room.capacity} pessoas'),
                        trailing: Text('R\$ ${room.dailyRate.toStringAsFixed(0)}/noite'),
                        onTap: () {
                          setState(() {
                            _selectedRoomId = room.id;
                            _selectedRoomNumber = room.number;
                            _selectedRoomName = room.name;
                            _dailyRate = room.dailyRate;
                            _dailyRateController.text = room.dailyRate.toStringAsFixed(2);
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const Center(child: Text('Erro ao carregar quartos')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
