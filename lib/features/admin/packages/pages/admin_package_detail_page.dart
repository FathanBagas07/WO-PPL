
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/entities/wedding_package.dart';
import '../providers/package_provider.dart';

import '../../../widgets/home/app_bottom_nav_bar.dart';
import '../../../widgets/home/app_home_header.dart';
import '../../../widgets/home/app_surface_card.dart';

class AdminPackageDetailPage extends StatefulWidget {
  final String? packageId;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;

  const AdminPackageDetailPage({
    super.key,
    this.packageId,
    this.currentNavIndex = 2,
    this.onNavTap,
  });

  @override
  State<AdminPackageDetailPage> createState() =>
      _AdminPackageDetailPageState();
}

class _AdminPackageDetailPageState
    extends State<AdminPackageDetailPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  final List<_PackageServiceForm> _serviceForms = [];

  PackageStatus _status = PackageStatus.active;

  bool _isLoading = false;
  bool _isSaving = false;
  String? _loadError;

  bool get _isEditMode => widget.packageId != null;

  static const List<String> _navItems = [
    'Beranda',
    'Klien',
    'Paket',
    'Vendor',
    'Jadwal',
  ];

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      _loadPackage();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();

    for (final service in _serviceForms) {
      service.dispose();
    }

    super.dispose();
  }

  Future<void> _loadPackage() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final provider = context.read<PackageProvider>();
      final package = await provider.getPackage(widget.packageId!);

      if (!mounted) return;

      if (package == null) {
        setState(() {
          _loadError = 'Paket tidak ditemukan.';
          _isLoading = false;
        });
        return;
      }

      _nameController.text = package.name;
      _descriptionController.text = package.description;
      _priceController.text = package.price.toString();
      _status = package.status;

      for (final service in package.services) {
        _serviceForms.add(
          _PackageServiceForm(
            serviceId: service.serviceId,
            name: service.name,
            description: service.description,
          ),
        );
      }

      setState(() {
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadError = 'Gagal memuat data paket. Silakan coba kembali.';
        _isLoading = false;
      });
    }
  }

  void _addService() {
    setState(() {
      _serviceForms.add(_PackageServiceForm());
    });
  }

  void _removeService(int index) {
    setState(() {
      final service = _serviceForms.removeAt(index);
      service.dispose();
    });
  }

  int? _parsePrice(String value) {
    final normalized = value.trim().replaceAll('.', '').replaceAll(' ', '');

    if (normalized.isEmpty) return null;

    return int.tryParse(normalized);
  }

  String? _validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Harga paket wajib diisi.';
    }

    final normalized = value.trim().replaceAll('.', '').replaceAll(' ', '');
    final price = int.tryParse(normalized);

    if (price == null) {
      return 'Masukkan harga dalam angka yang valid.';
    }

    if (price < 0) {
      return 'Harga paket tidak boleh kurang dari Rp0.';
    }

    return null;
  }

  Future<void> _savePackage() async {
    if (!_formKey.currentState!.validate()) return;

    final price = _parsePrice(_priceController.text);

    if (price == null || price < 0) return;

    final services = <PackageService>[];

    for (var index = 0; index < _serviceForms.length; index++) {
      final form = _serviceForms[index];

      final name = form.nameController.text.trim();
      final description = form.descriptionController.text.trim();

      if (name.isEmpty) continue;

      services.add(
        PackageService(
          serviceId: form.serviceId ??
              '${DateTime.now().microsecondsSinceEpoch}_$index',
          name: name,
          description: description,
        ),
      );
    }

    final now = DateTime.now();

    final package = WeddingPackage(
      packageId: widget.packageId ?? '',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: price,
      services: services,
      status: _status,
      createdAt: now,
      updatedAt: now,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      final provider = context.read<PackageProvider>();

      if (_isEditMode) {
        final existingPackage =
            await provider.getPackage(widget.packageId!);

        if (existingPackage == null) {
          throw Exception('Paket tidak ditemukan.');
        }

        final updatedPackage = package.copyWith(
          createdAt: existingPackage.createdAt,
        );

        await provider.updatePackage(updatedPackage);
      } else {
        await provider.createPackage(package);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Paket berhasil diperbarui.'
                : 'Paket berhasil ditambahkan.',
          ),
        ),
      );

      context.goNamed('admin-packages');
    } catch (error) {
      if (!mounted) return;

      final message =
          context.read<PackageProvider>().errorMessage ??
              'Gagal menyimpan paket. Silakan coba kembali.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _cancel() {
    context.goNamed('admin-packages');
  }

  void _handleNavigation(int index) {
    if (widget.onNavTap != null) {
      widget.onNavTap!(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const AppHomeHeader(
              subtitle: 'RUANG ADMIN WO',
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        currentIndex: widget.currentNavIndex,
        onTap: _handleNavigation,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_loadError != null) {
      return _buildLoadError();
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          _buildPageHeading(),
          const SizedBox(height: 20),
          _buildPackageInformation(),
          const SizedBox(height: 16),
          _buildServiceSection(),
          const SizedBox(height: 24),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildPageHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isEditMode ? 'Edit paket' : 'Tambah paket',
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _isEditMode
              ? 'Perbarui informasi paket pernikahan.'
              : 'Lengkapi informasi untuk membuat paket baru.',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPackageInformation() {
    return AppSurfaceCard(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi paket',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          _buildFieldLabel('Nama paket'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(
              hintText: 'Contoh: Paket Intimate Wedding',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nama paket wajib diisi.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildFieldLabel('Deskripsi paket'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              hintText: 'Deskripsi singkat mengenai paket...',
            ),
          ),
          const SizedBox(height: 16),
          _buildFieldLabel('Harga dasar'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
            ),
            decoration: _inputDecoration(
              hintText: 'Contoh: 15000000',
              prefixText: 'Rp ',
            ),
            validator: _validatePrice,
          ),
          const SizedBox(height: 6),
          Text(
            'Masukkan harga dalam Rupiah. Pemisah ribuan berupa titik diperbolehkan.',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _buildFieldLabel('Status paket'),
          const SizedBox(height: 8),
          DropdownButtonFormField<PackageStatus>(
            initialValue: _status,
            decoration: _inputDecoration(),
            items: PackageStatus.values.map((status) {
              return DropdownMenuItem(
                value: status,
                child: Text(status.name),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _status = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSection() {
    return AppSurfaceCard(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Layanan termasuk',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tambahkan layanan yang termasuk dalam paket ini.',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (_serviceForms.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Belum ada layanan yang ditambahkan.',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ...List.generate(
            _serviceForms.length,
            (index) => _buildServiceItem(index),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _addService,
            icon: const Icon(Icons.add),
            label: const Text('Tambah layanan'),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceItem(int index) {
    final service = _serviceForms[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Layanan ${index + 1}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _removeService(index),
                tooltip: 'Hapus layanan',
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          TextFormField(
            controller: service.nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(
              hintText: 'Nama layanan',
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: service.descriptionController,
            maxLines: 2,
            decoration: _inputDecoration(
              hintText: 'Deskripsi layanan (opsional)',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _savePackage,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    _isEditMode ? 'Simpan perubahan' : 'Simpan paket',
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isSaving ? null : _cancel,
            child: const Text('Batal'),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 42,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            Text(
              _loadError!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _loadPackage,
              child: const Text('Coba lagi'),
            ),
            TextButton(
              onPressed: _cancel,
              child: const Text('Kembali ke katalog'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? hintText,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixText: prefixText,
      filled: true,
      fillColor: Theme.of(context).scaffoldBackgroundColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Theme.of(context).dividerColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Theme.of(context).dividerColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1.5,
        ),
      ),
    );
  }
}

class _PackageServiceForm {
  final String? serviceId;
  final TextEditingController nameController;
  final TextEditingController descriptionController;

  _PackageServiceForm({
    this.serviceId,
    String name = '',
    String description = '',
  })  : nameController = TextEditingController(text: name),
        descriptionController = TextEditingController(text: description);

  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
  }
}
