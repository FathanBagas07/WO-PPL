
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_theme.dart';
import '../../../widgets/home/app_bottom_nav_bar.dart';
import '../../../widgets/home/app_home_header.dart';
import '../../../widgets/home/app_surface_card.dart';
import '../providers/client_provider.dart';
import '../../../../domain/entities/client.dart';

class ClientListPage extends StatelessWidget {
  const ClientListPage({super.key});

  static const _navItems = [
    'Beranda',
    'Klien',
    'Paket',
    'Vendor',
    'Jadwal',
  ];

  void _handleNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/admin');
        break;
      case 1:
        context.go('/admin/clients');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WOrganiceColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const AppHomeHeader(subtitle: 'RUANG ADMIN WO'),
            Expanded(
              child: Consumer<ClientProvider>(
                builder: (context, provider, _) {
                  return RefreshIndicator(
                    onRefresh: provider.loadClients,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        WOrganiceSpacing.lg,
                        WOrganiceSpacing.md,
                        WOrganiceSpacing.lg,
                        WOrganiceSpacing.lg,
                      ),
                      children: [
                        Text(
                          'Klien & acara',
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
                          'Kelola data pasangan yang menggunakan layanan WOrganice.',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: WOrganiceColors.muted,
                                  ),
                        ),
                        const SizedBox(height: WOrganiceSpacing.md),
                        TextField(
                          onChanged: provider.setSearchQuery,
                          decoration: const InputDecoration(
                            hintText: 'Cari nama pasangan, email, atau kontak',
                            prefixIcon: Icon(Icons.search),
                          ),
                        ),
                        const SizedBox(height: WOrganiceSpacing.md),
                        DropdownButtonFormField<ClientFilter>(
                          initialValue: provider.filter,
                          decoration: const InputDecoration(
                            labelText: 'Filter status',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: ClientFilter.all,
                              child: Text('Semua status'),
                            ),
                            DropdownMenuItem(
                              value: ClientFilter.active,
                              child: Text('Aktif'),
                            ),
                            DropdownMenuItem(
                              value: ClientFilter.inactive,
                              child: Text('Nonaktif'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              provider.setFilter(value);
                            }
                          },
                        ),
                        const SizedBox(height: WOrganiceSpacing.md),
                        _ClientSummary(
                          total: provider.clients.length,
                          active: provider.activeClientCount,
                          inactive: provider.inactiveClientCount,
                        ),
                        const SizedBox(height: WOrganiceSpacing.md),
                        SizedBox(
                          height: WOrganiceSpacing.minTouchTarget,
                          child: FilledButton.icon(
                            onPressed: () =>
                                context.push('/admin/clients/new'),
                            icon: const Icon(Icons.add),
                            label: const Text('Tambah klien'),
                          ),
                        ),
                        const SizedBox(height: WOrganiceSpacing.md),
                        if (provider.isLoading && provider.clients.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(WOrganiceSpacing.xl),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (provider.errorMessage != null &&
                            provider.clients.isEmpty)
                          _ClientErrorState(
                            message: provider.errorMessage!,
                            onRetry: provider.loadClients,
                          )
                        else if (provider.clients.isEmpty)
                          const _ClientEmptyState(
                            message: 'Belum ada data klien.',
                          )
                        else if (provider.filteredClients.isEmpty)
                          const _ClientEmptyState(
                            message: 'Klien tidak ditemukan.',
                          )
                        else
                          for (final client in provider.filteredClients) ...[
                            _ClientCard(
                              client: client,
                              onEdit: () => context.push(
                                '/admin/clients/${client.clientId}/edit',
                              ),
                              onDeactivate: () => _confirmDeactivate(
                                context,
                                provider,
                                client,
                              ),
                            ),
                            const SizedBox(height: WOrganiceSpacing.md),
                          ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        currentIndex: 1,
        onTap: (index) => _handleNavTap(context, index),
      ),
    );
  }

  Future<void> _confirmDeactivate(
    BuildContext context,
    ClientProvider provider,
    Client client,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nonaktifkan klien?'),
        content: Text(
          'Data ${client.namaPasangan} akan ditandai sebagai nonaktif.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Nonaktifkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await provider.deactivateClient(client.clientId);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Klien berhasil dinonaktifkan.'
              : provider.errorMessage ?? 'Gagal menonaktifkan klien.',
        ),
      ),
    );
  }
}

class _ClientSummary extends StatelessWidget {
  final int total;
  final int active;
  final int inactive;

  const _ClientSummary({
    required this.total,
    required this.active,
    required this.inactive,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: WOrganiceColors.pale,
      child: Row(
        children: [
          _SummaryItem(label: 'Total', value: total),
          _SummaryItem(label: 'Aktif', value: active),
          _SummaryItem(label: 'Nonaktif', value: inactive),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final int value;

  const _SummaryItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: WOrganiceColors.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
        ],
      ),
    );
  }
}

class _ClientCard extends StatelessWidget {
  final Client client;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;

  const _ClientCard({
    required this.client,
    required this.onEdit,
    required this.onDeactivate,
  });

  @override
  Widget build(BuildContext context) {
    final active = client.isActive;

    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  client.namaPasangan,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: WOrganiceColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'deactivate') onDeactivate();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Ubah profil'),
                  ),
                  if (active)
                    const PopupMenuItem(
                      value: 'deactivate',
                      child: Text('Nonaktifkan'),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Text(
            client.email,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xxs),
          Text(
            client.kontak,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.sm),
          Row(
            children: [
              Icon(
                active ? Icons.check_circle : Icons.block,
                size: 16,
                color: active
                    ? WOrganiceColors.sage
                    : WOrganiceColors.muted,
              ),
              const SizedBox(width: WOrganiceSpacing.xxs),
              Text(
                active ? 'Aktif' : 'Nonaktif',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: active
                          ? WOrganiceColors.sage
                          : WOrganiceColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: const Text('Lihat / ubah profil'),
          ),
        ],
      ),
    );
  }
}

class _ClientEmptyState extends StatelessWidget {
  final String message;

  const _ClientEmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(WOrganiceSpacing.xl),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: WOrganiceColors.muted,
              ),
        ),
      ),
    );
  }
}

class _ClientErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ClientErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: WOrganiceSpacing.sm),
        OutlinedButton(
          onPressed: onRetry,
          child: const Text('Coba lagi'),
        ),
      ],
    );
  }
}