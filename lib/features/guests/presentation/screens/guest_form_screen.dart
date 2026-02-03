import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/form_validators.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/loading_button.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/guests_controller.dart';
import '../../domain/entities/guest_entity.dart';

class GuestFormScreen extends ConsumerStatefulWidget {
  final String? guestId;

  const GuestFormScreen({
    super.key,
    this.guestId,
  });

  @override
  ConsumerState<GuestFormScreen> createState() => _GuestFormScreenState();
}

class _GuestFormScreenState extends ConsumerState<GuestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditing = false;

  // Controllers
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _secondaryPhoneController;
  late final TextEditingController _documentNumberController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _occupationController;
  late final TextEditingController _companyController;
  late final TextEditingController _notesController;

  // Address controllers
  late final TextEditingController _streetController;
  late final TextEditingController _numberController;
  late final TextEditingController _complementController;
  late final TextEditingController _neighborhoodController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _zipCodeController;

  // State
  String _documentType = 'CPF';
  DateTime? _birthDate;
  bool _isVip = false;

  // Formatters
  final _cpfFormatter = MaskTextInputFormatter(
    mask: '###.###.###-##',
    filter: {'#': RegExp(r'[0-9]')},
  );
  final _phoneFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );
  final _zipCodeFormatter = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {'#': RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    super.initState();
    _isEditing = widget.guestId != null;
    _initControllers();
  }

  void _initControllers() {
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _secondaryPhoneController = TextEditingController();
    _documentNumberController = TextEditingController();
    _nationalityController = TextEditingController(text: 'Brasileiro(a)');
    _occupationController = TextEditingController();
    _companyController = TextEditingController();
    _notesController = TextEditingController();
    _streetController = TextEditingController();
    _numberController = TextEditingController();
    _complementController = TextEditingController();
    _neighborhoodController = TextEditingController();
    _cityController = TextEditingController();
    _stateController = TextEditingController();
    _zipCodeController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _secondaryPhoneController.dispose();
    _documentNumberController.dispose();
    _nationalityController.dispose();
    _occupationController.dispose();
    _companyController.dispose();
    _notesController.dispose();
    _streetController.dispose();
    _numberController.dispose();
    _complementController.dispose();
    _neighborhoodController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  void _loadGuestData(GuestEntity guest) {
    _nameController.text = guest.name;
    _emailController.text = guest.email;
    _phoneController.text = guest.phone;
    _secondaryPhoneController.text = guest.secondaryPhone ?? '';
    _documentType = guest.documentType;
    _documentNumberController.text = guest.documentNumber;
    _nationalityController.text = guest.nationality ?? 'Brasileiro(a)';
    _occupationController.text = guest.occupation ?? '';
    _companyController.text = guest.company ?? '';
    _notesController.text = guest.notes ?? '';
    _birthDate = guest.birthDate;
    _isVip = guest.isVip;

    if (guest.address != null) {
      _streetController.text = guest.address!.street;
      _numberController.text = guest.address!.number;
      _complementController.text = guest.address!.complement ?? '';
      _neighborhoodController.text = guest.address!.neighborhood;
      _cityController.text = guest.address!.city;
      _stateController.text = guest.address!.state;
      _zipCodeController.text = guest.address!.zipCode;
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserIdProvider)!;

      AddressInfo? address;
      if (_streetController.text.isNotEmpty) {
        address = AddressInfo(
          street: _streetController.text.trim(),
          number: _numberController.text.trim(),
          complement: _complementController.text.trim().isEmpty
              ? null
              : _complementController.text.trim(),
          neighborhood: _neighborhoodController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          zipCode: _zipCodeController.text.trim(),
        );
      }

      final guest = GuestEntity(
        id: widget.guestId ?? '',
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        secondaryPhone: _secondaryPhoneController.text.trim().isEmpty
            ? null
            : _secondaryPhoneController.text.trim(),
        documentType: _documentType,
        documentNumber: _documentNumberController.text.trim(),
        nationality: _nationalityController.text.trim(),
        occupation: _occupationController.text.trim().isEmpty
            ? null
            : _occupationController.text.trim(),
        company: _companyController.text.trim().isEmpty
            ? null
            : _companyController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        birthDate: _birthDate,
        address: address,
        isVip: _isVip,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        createdBy: userId,
      );

      if (_isEditing) {
        await ref.read(guestControllerProvider.notifier).updateGuest(guest);
      } else {
        await ref.read(guestControllerProvider.notifier).createGuest(guest);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Hóspede atualizado com sucesso!'
                  : 'Hóspede cadastrado com sucesso!',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: AppColors.error,
          ),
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
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Load guest data if editing
    if (_isEditing) {
      final guestAsync = ref.watch(guestByIdProvider(widget.guestId!));
      guestAsync.whenData((guest) {
        if (guest != null && _nameController.text.isEmpty) {
          _loadGuestData(guest);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Hóspede' : 'Novo Hóspede'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Personal Info Section
            _buildSectionTitle(theme, 'Informações Pessoais', Icons.person),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _nameController,
              label: 'Nome Completo *',
              hint: 'Nome do hóspede',
              prefixIcon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: (value) => FormValidators.required(value, 'Nome'),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _documentType,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de Documento',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    items: AppConstants.documentTypes
                        .map((type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ))
                        .toList(),
                    onChanged: _isLoading
                        ? null
                        : (value) {
                            setState(() => _documentType = value!);
                          },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: CustomTextField(
                    controller: _documentNumberController,
                    label: 'Número do Documento *',
                    hint: _documentType == 'CPF' ? '000.000.000-00' : 'Número',
                    prefixIcon: Icons.numbers,
                    inputFormatters:
                        _documentType == 'CPF' ? [_cpfFormatter] : null,
                    validator: _documentType == 'CPF'
                        ? FormValidators.cpf
                        : (value) => FormValidators.required(value, 'Documento'),
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _emailController,
              label: 'E-mail *',
              hint: 'email@exemplo.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: FormValidators.email,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _phoneController,
                    label: 'Telefone *',
                    hint: '(00) 00000-0000',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [_phoneFormatter],
                    validator: FormValidators.phone,
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _secondaryPhoneController,
                    label: 'Telefone Secundário',
                    hint: '(00) 00000-0000',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [_phoneFormatter],
                    validator: FormValidators.phoneOptional,
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Birth Date
            InkWell(
              onTap: _isLoading ? null : _selectBirthDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Data de Nascimento',
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
                child: Text(
                  _birthDate != null
                      ? '${_birthDate!.day.toString().padLeft(2, '0')}/${_birthDate!.month.toString().padLeft(2, '0')}/${_birthDate!.year}'
                      : 'Selecione a data',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _birthDate != null
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _nationalityController,
                    label: 'Nacionalidade',
                    prefixIcon: Icons.flag_outlined,
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _occupationController,
                    label: 'Profissão',
                    prefixIcon: Icons.work_outline,
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _companyController,
              label: 'Empresa',
              prefixIcon: Icons.business_outlined,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            // Address Section
            _buildSectionTitle(theme, 'Endereço', Icons.home),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomTextField(
                    controller: _zipCodeController,
                    label: 'CEP',
                    hint: '00000-000',
                    prefixIcon: Icons.location_on_outlined,
                    keyboardType: TextInputType.number,
                    inputFormatters: [_zipCodeFormatter],
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: CustomTextField(
                    controller: _streetController,
                    label: 'Rua',
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: _numberController,
                    label: 'Número',
                    keyboardType: TextInputType.number,
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: CustomTextField(
                    controller: _complementController,
                    label: 'Complemento',
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _neighborhoodController,
              label: 'Bairro',
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomTextField(
                    controller: _cityController,
                    label: 'Cidade',
                    enabled: !_isLoading,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    controller: _stateController,
                    label: 'Estado',
                    enabled: !_isLoading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Additional Info Section
            _buildSectionTitle(theme, 'Informações Adicionais', Icons.info),
            const SizedBox(height: 16),

            // VIP Switch
            SwitchListTile(
              title: const Text('Hóspede VIP'),
              subtitle: const Text('Marcar como hóspede especial'),
              secondary: Icon(
                Icons.star,
                color: _isVip ? AppColors.accentGold : null,
              ),
              value: _isVip,
              onChanged: _isLoading
                  ? null
                  : (value) {
                      setState(() => _isVip = value);
                    },
            ),
            const SizedBox(height: 16),

            CustomTextField(
              controller: _notesController,
              label: 'Observações',
              hint: 'Preferências, restrições, etc.',
              prefixIcon: Icons.notes_outlined,
              maxLines: 3,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 32),

            // Submit Button
            LoadingButton(
              onPressed: _handleSubmit,
              isLoading: _isLoading,
              text: _isEditing ? 'Salvar Alterações' : 'Cadastrar Hóspede',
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

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
      locale: const Locale('pt', 'BR'),
    );

    if (date != null) {
      setState(() => _birthDate = date);
    }
  }
}
