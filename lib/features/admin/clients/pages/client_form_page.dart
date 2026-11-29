
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_theme.dart';
import '../../../../domain/entities/client.dart';
import '../providers/client_provider.dart';

class ClientFormPage extends StatefulWidget {
  final String? clientId;

  const ClientFormPage({
    super.key,
    this.clientId,
  });

  bool get isEditMode => clientId != null;

  @override
  State<ClientFormPage> createState() => _ClientFormPageState();
}

class _ClientFormPageState extends State<ClientFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _partnerOneController = TextEditingController();
  final _partnerTwoController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactController = TextEditingController();

  Client? _originalClient;

  ClientStatus _status = ClientStatus.active;

  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();

    if (widget.isEditMode) {
      _loadClient();
    } else {
      _isInitialized = true;
    }
  }

  Future<void> _loadClient() async {
    setState(() => _isLoading = true);

    final client = await context
        .read<ClientProvider>()
        .getClientById(widget.clientId!);

    if (!mounted) return;

    if (client == null) {
      setState(() {
        _isLoading = false;
        _isInitialized = false;
      });
      return;
    }

    _originalClient = client;

    _partnerOneController.text = client.namaPasangan1;
    _partnerTwoController.text = client.namaPasangan2;
    _emailController.text = client.email;
    _contactController.text = client.kontak;
    _status = client.status;

    setState(() {
      _isLoading = false;
      _isInitialized = true;
    });
  }

  @override
  void dispose() {
    _partnerOneController.dispose();
    _partnerTwoController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final requiredError = _validateRequired(value, 'Email');

    if (requiredError != null) return requiredError;

    final email = value!.trim();
    final emailPattern = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if (!emailPattern.hasMatch(email)) {
      return 'Format email tidak valid';
    }

    return null;
  }

  String? _validateContact(String? value) {
    final requiredError = _validateRequired(value, 'Nomor kontak');

    if (requiredError != null) return requiredError;

    final contact = value!.trim();

    if (contact.length < 8) {
      return 'Nomor kontak terlalu pendek';
    }

    return null;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ClientProvider>();

    bool success;

    if (widget.isEditMode) {
      final original = _originalClient;

      if (original == null) return;

      final updatedClient = Client(
        clientId: original.clientId,
        userId: original.userId,
        namaPasangan1: _partnerOneController.text.trim(),
        namaPasangan2: _partnerTwoController.text.trim(),
        email: _emailController.text.trim(),
        kontak: _contactController.text.trim(),
        status: _status,
        createdAt: original.createdAt,
        updatedAt: DateTime.now(),
      );

      success = await provider.updateClient(updatedClient);
    } else {
      success = await provider.createClient(
        namaPasangan1: _partnerOneController.text.trim(),
        namaPasangan2: _partnerTwoController.text.trim(),
        email: _emailController.text.trim(),
        kontak: _contactController.text.trim(),
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditMode
                ? 'Profil pasangan berhasil diperbarui'
                : 'Klien berhasil ditambahkan',
          ),
        ),
      );

      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Gagal menyimpan data klien',
          ),
          backgroundColor: WOrganiceColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.isEditMode;

    return Scaffold(
      backgroundColor: WOrganiceColors.bg,
      appBar: AppBar(
        backgroundColor: WOrganiceColors.white,
        foregroundColor: WOrganiceColors.ink,
        elevation: 0,
        title: Text(
          isEditMode ? 'Ubah profil pasangan' : 'Tambah klien',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _buildBody(isEditMode),
    );
  }

  Widget _buildBody(bool isEditMode) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: WOrganiceColors.primary,
        ),
      );
    }

    if (!_isInitialized) {
      return _buildLoadError();
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(WOrganiceSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil pasangan',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(
                          color: WOrganiceColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: WOrganiceSpacing.xxs),
                  Text(
                    'Lengkapi informasi pasangan dan kontak klien.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: WOrganiceColors.muted,
                        ),
                  ),
                  const SizedBox(height: WOrganiceSpacing.lg),

                  _buildTextField(
                    label: 'Nama pasangan 1 *',
                    hint: 'Masukkan nama pasangan pertama',
                    controller: _partnerOneController,
                    validator: (value) =>
                        _validateRequired(value, 'Nama pasangan 1'),
                    textCapitalization: TextCapitalization.words,
                  ),

                  const SizedBox(height: WOrganiceSpacing.md),

                  _buildTextField(
                    label: 'Nama pasangan 2 *',
                    hint: 'Masukkan nama pasangan kedua',
                    controller: _partnerTwoController,
                    validator: (value) =>
                        _validateRequired(value, 'Nama pasangan 2'),
                    textCapitalization: TextCapitalization.words,
                  ),

                  const SizedBox(height: WOrganiceSpacing.md),

                  _buildTextField(
                    label: 'Email *',
                    hint: 'contoh@email.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),

                  const SizedBox(height: WOrganiceSpacing.md),

                  _buildTextField(
                    label: 'Nomor kontak *',
                    hint: 'Contoh: 081234567890',
                    controller: _contactController,
                    keyboardType: TextInputType.phone,
                    validator: _validateContact,
                  ),

                  const SizedBox(height: WOrganiceSpacing.md),

                  _buildStatusField(isEditMode),

                  const SizedBox(height: WOrganiceSpacing.lg),

                  _buildAccountInfo(),
                ],
              ),
            ),
          ),

          _buildBottomActions(isEditMode),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required FormFieldValidator<String> validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: WOrganiceColors.ink,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: WOrganiceSpacing.xs),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          validator: validator,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: WOrganiceColors.ink,
              ),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: WOrganiceColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: WOrganiceSpacing.md,
              vertical: WOrganiceSpacing.md,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                WOrganiceSpacing.controlRadius,
              ),
              borderSide: const BorderSide(
                color: WOrganiceColors.line,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                WOrganiceSpacing.controlRadius,
              ),
              borderSide: const BorderSide(
                color: WOrganiceColors.primary,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                WOrganiceSpacing.controlRadius,
              ),
              borderSide: const BorderSide(
                color: WOrganiceColors.error,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                WOrganiceSpacing.controlRadius,
              ),
              borderSide: const BorderSide(
                color: WOrganiceColors.error,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusField(bool isEditMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status profil',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: WOrganiceColors.ink,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: WOrganiceSpacing.xs),
        DropdownButtonFormField<ClientStatus>(
          initialValue: _status,
          decoration: InputDecoration(
            filled: true,
            fillColor: WOrganiceColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: WOrganiceSpacing.md,
              vertical: WOrganiceSpacing.sm,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                WOrganiceSpacing.controlRadius,
              ),
              borderSide: const BorderSide(
                color: WOrganiceColors.line,
              ),
            ),
          ),
          items: const [
            DropdownMenuItem(
              value: ClientStatus.active,
              child: Text('Aktif'),
            ),
            DropdownMenuItem(
              value: ClientStatus.inactive,
              child: Text('Nonaktif'),
            ),
          ],
          onChanged: isEditMode
              ? (value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                }
              : null,
        ),
        if (!isEditMode)
          Padding(
            padding: const EdgeInsets.only(top: WOrganiceSpacing.xs),
            child: Text(
              'Klien baru akan dibuat dengan status Aktif.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: WOrganiceColors.muted,
                  ),
            ),
          ),
      ],
    );
  }

  Widget _buildAccountInfo() {
    final userId = _originalClient?.userId;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(WOrganiceSpacing.md),
      decoration: BoxDecoration(
        color: WOrganiceColors.pale,
        borderRadius: BorderRadius.circular(
          WOrganiceSpacing.cardRadius,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Akun Klien',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xxs),
          Text(
            userId == null || userId.isEmpty
                ? 'Belum terhubung dengan akun autentikasi.'
                : 'Sudah terhubung dengan akun Klien.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(bool isEditMode) {
    return Consumer<ClientProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(WOrganiceSpacing.lg),
          decoration: const BoxDecoration(
            color: WOrganiceColors.white,
            border: Border(
              top: BorderSide(color: WOrganiceColors.line),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              width: double.infinity,
              height: WOrganiceSpacing.minTouchTarget,
              child: ElevatedButton(
                onPressed: provider.isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: WOrganiceColors.primary,
                  foregroundColor: WOrganiceColors.white,
                  disabledBackgroundColor: WOrganiceColors.line,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      WOrganiceSpacing.controlRadius,
                    ),
                  ),
                ),
                child: provider.isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: WOrganiceColors.white,
                        ),
                      )
                    : Text(
                        isEditMode ? 'Simpan perubahan' : 'Simpan klien',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WOrganiceSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: WOrganiceColors.error,
            ),
            const SizedBox(height: WOrganiceSpacing.md),
            Text(
              'Data klien tidak dapat dimuat.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: WOrganiceColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: WOrganiceSpacing.md),
            ElevatedButton(
              onPressed: _loadClient,
              child: const Text('Coba lagi'),
            ),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}
