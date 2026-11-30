
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../domain/entities/wedding_package.dart';
import '../providers/package_provider.dart';

import '../../../widgets/home/app_bottom_nav_bar.dart';
import '../../../widgets/home/app_home_header.dart';
import '../../../widgets/home/app_soft_action_button.dart';
import '../../../widgets/home/app_surface_card.dart';

class AdminWeddingPackagesPage extends StatelessWidget {
  final String contextSubtitle;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;
  final ValueChanged<WeddingPackage>? onDetailTap;
  final VoidCallback? onAddPackageTap;

  const AdminWeddingPackagesPage({
    super.key,
    this.contextSubtitle = 'Kelola katalog paket pernikahan',
    this.currentNavIndex = 2,
    this.onNavTap,
    this.onDetailTap,
    this.onAddPackageTap,
  });

  static const List<String> _navItems = [
    'Beranda',
    'Klien',
    'Paket',
    'Vendor',
    'Jadwal',
  ];

  void _handleAddPackage(BuildContext context) {
    if (onAddPackageTap != null) {
      onAddPackageTap!();
      return;
    }

    context.pushNamed('admin-package-new');
  }

  void _handleDetail(
    BuildContext context,
    WeddingPackage package,
  ) {
    if (onDetailTap != null) {
      onDetailTap!(package);
      return;
    }

    context.pushNamed(
      'admin-package-edit',
      pathParameters: {
        'packageId': package.packageId,
      },
    );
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
              child: Consumer<PackageProvider>(
                builder: (context, provider, child) {
                  return _buildContent(context, provider);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        currentIndex: currentNavIndex,
        onTap: onNavTap ?? (index) {
          _handleNavigation(context, index);
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    PackageProvider provider,
  ) {
    return RefreshIndicator(
      onRefresh: provider.loadPackages,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          _buildPageHeading(),
          const SizedBox(height: 20),

          _buildAddPackageButton(context),

          const SizedBox(height: 20),

          _buildCatalogHeading(provider),

          const SizedBox(height: 12),

          if (provider.isLoading && provider.packages.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (provider.errorMessage != null &&
              provider.packages.isEmpty)
            _buildErrorState(provider)
          else if (provider.packages.isEmpty)
            _buildEmptyState(context)
          else
            ...provider.packages.map(
              (package) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildPackageCard(
                  context,
                  package,
                ),
              ),
            ),

          const SizedBox(height: 12),

          _buildCatalogNote(),
        ],
      ),
    );
  }

  Widget _buildPageHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Paket pernikahan',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: Color(0xFF542E3C),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          contextSubtitle,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF756068),
          ),
        ),
      ],
    );
  }

  Widget _buildAddPackageButton(BuildContext context) {
    return AppSoftActionButton(
      label: '+ Tambah paket',
      onPressed: () => _handleAddPackage(context),
    );
  }

  Widget _buildCatalogHeading(PackageProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Daftar paket',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF542E3C),
          ),
        ),
        Text(
          '${provider.packages.length} paket',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF756068),
          ),
        ),
      ],
    );
  }

  Widget _buildPackageCard(
    BuildContext context,
    WeddingPackage package,
  ) {
    final isActive = package.isActive;

    return AppSurfaceCard(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  package.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF542E3C),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildStatusLabel(package.status),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            _formatRupiah(package.price),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF924D65),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Layanan termasuk',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF756068),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            _buildServicesSummary(package.services),
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF756068),
            ),
          ),

          const SizedBox(height: 14),

          const Divider(
            height: 1,
            color: Color(0xFFEADADD),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Icon(
                isActive
                    ? Icons.check_circle_outline
                    : Icons.pause_circle_outline,
                size: 17,
                color: isActive
                    ? const Color(0xFF47634C)
                    : const Color(0xFF815719),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isActive
                      ? 'Paket tersedia'
                      : 'Paket tidak ditampilkan sebagai aktif',
                  style: TextStyle(
                    fontSize: 11,
                    color: isActive
                        ? const Color(0xFF47634C)
                        : const Color(0xFF815719),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  _handleDetail(context, package);
                },
                child: const Text(
                  'Lihat detail',
                  style: TextStyle(
                    color: Color(0xFF924D65),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusLabel(PackageStatus status) {
    final isActive = status == PackageStatus.active;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFFE8F0E8)
            : const Color(0xFFF8E9EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.name,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isActive
              ? const Color(0xFF47634C)
              : const Color(0xFF924D65),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 42,
            color: Color(0xFF924D65),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada paket pernikahan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF542E3C),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tambahkan paket pertama untuk mulai mengelola katalog.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Color(0xFF756068),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _handleAddPackage(context),
            child: const Text(
              'Tambah paket',
              style: TextStyle(
                color: Color(0xFF924D65),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(PackageProvider provider) {
    return AppSurfaceCard(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 36,
            color: Color(0xFFA33F3F),
          ),
          const SizedBox(height: 10),
          const Text(
            'Gagal memuat katalog paket',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF542E3C),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            provider.errorMessage ?? 'Terjadi kesalahan.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF756068),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: provider.loadPackages,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogNote() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF8E9EC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 18,
            color: Color(0xFF924D65),
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Katalog ini menyimpan paket yang dapat dikelola Admin. '
              'Paket nonaktif tetap tersimpan dan dapat diaktifkan kembali.',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: Color(0xFF756068),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildServicesSummary(List<PackageService> services) {
    if (services.isEmpty) {
      return 'Belum ada layanan yang ditambahkan.';
    }

    return services.map((service) => service.name).join(' • ');
  }

  String _formatRupiah(int price) {
    final digits = price.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);

      final remaining = digits.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString()}';
  }

  void _handleNavigation(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/admin');
        break;
      case 1:
        context.go('/admin/clients');
        break;
      case 2:
        context.go('/admin/packages');
        break;
      case 4:
        context.go('/admin/events');
        break;
    }
  }
}
