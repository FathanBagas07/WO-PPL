
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_theme.dart';
import '../../../domain/entities/client.dart';
import '../../../domain/entities/event.dart';
import '../clients/providers/client_provider.dart';
import '../events/providers/event_provider.dart';
import '../../widgets/home/app_bottom_nav_bar.dart';
import '../../widgets/home/app_home_header.dart';
import '../../widgets/home/app_soft_action_button.dart';
import '../../widgets/home/app_surface_card.dart';


class AdminHomePage extends StatefulWidget {
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;
  final VoidCallback? onLogoutTap;

  const AdminHomePage({
    super.key,
    this.currentNavIndex = 0,
    this.onNavTap,
    this.onLogoutTap,
  });

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  static const _navItems = [
    'Beranda',
    'Klien',
    'Paket',
    'Vendor',
    'Jadwal',
  ];

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();

    _selectedIndex = widget.currentNavIndex;

    // Ambil data acara ketika dashboard pertama kali dibuka.
    context.read<EventProvider>().loadEvents();
  }

  @override
  void didUpdateWidget(covariant AdminHomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentNavIndex != widget.currentNavIndex) {
      _selectedIndex = widget.currentNavIndex;
    }
  }

  void _handleNavTap(int index) {
    setState(() => _selectedIndex = index);
    widget.onNavTap?.call(index);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 4 && hour < 11) {
      return 'Selamat pagi, Admin WO';
    }

    if (hour >= 11 && hour < 15) {
      return 'Selamat siang, Admin WO';
    }

    if (hour >= 15 && hour < 18) {
      return 'Selamat sore, Admin WO';
    }

    return 'Selamat malam, Admin WO';
  }

  String _formatDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  String _formatSchedule(Event event) {
    return '${_formatDate(event.eventDate)}'
        ' · ${event.startTime}–${event.endTime}';
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'planned':
        return 'Menunggu konfirmasi';
      case 'confirmed':
        return 'Terkonfirmasi';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return 'Status tidak diketahui';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'planned':
        return WOrganiceColors.warn;
      case 'confirmed':
        return WOrganiceColors.sage;
      case 'completed':
        return WOrganiceColors.primary;
      case 'cancelled':
        return WOrganiceColors.error;
      default:
        return WOrganiceColors.muted;
    }
  }

  Client? _findClient(
    List<Client> clients,
    String clientId,
  ) {
    for (final client in clients) {
      if (client.clientId == clientId) {
        return client;
      }
    }

    return null;
  }

  List<Event> _getDashboardEvents(List<Event> events) {
    final result = events
        .where((event) =>
            // ignore: unrelated_type_equality_checks
            event.status == 'planned' ||
            // ignore: unrelated_type_equality_checks
            event.status == 'confirmed')
        .toList();

    result.sort(
      (a, b) => a.eventDate.compareTo(b.eventDate),
    );

    return result;
  }

  int _countActiveEvents(List<Event> events) {
    return events.where((event) {
      // ignore: unrelated_type_equality_checks
      return event.status == 'planned' ||
          // ignore: unrelated_type_equality_checks
          event.status == 'confirmed';
    }).length;
  }

  int _countThisMonth(List<Event> events) {
    final now = DateTime.now();

    return events.where((event) {
      // ignore: unrelated_type_equality_checks
      return event.status != 'cancelled' &&
          event.eventDate.year == now.year &&
          event.eventDate.month == now.month;
    }).length;
  }

  int _countWaitingConfirmation(List<Event> events) {
    return events
        // ignore: unrelated_type_equality_checks
        .where((event) => event.status == 'planned')
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final clientProvider = context.watch<ClientProvider>();

    final events = eventProvider.events;
    final clients = clientProvider.clients;

    final isLoading =
        eventProvider.isLoading || clientProvider.isLoading;

    final errorMessage =
        eventProvider.errorMessage ??
        clientProvider.errorMessage;

    final dashboardEvents = _getDashboardEvents(events);

    return Scaffold(
      backgroundColor: WOrganiceColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            AppHomeHeader(
              subtitle: 'RUANG ADMIN WO',
              trailing: widget.onLogoutTap == null
                  ? null
                  : IconButton(
                      onPressed: widget.onLogoutTap,
                      icon: const Icon(Icons.logout),
                      color: WOrganiceColors.muted,
                      tooltip: 'Keluar',
                    ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await context.read<EventProvider>().loadEvents();
                  // ignore: use_build_context_synchronously
                  await context.read<ClientProvider>().loadClients();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    WOrganiceSpacing.lg,
                    WOrganiceSpacing.md,
                    WOrganiceSpacing.lg,
                    WOrganiceSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hari istimewa, tertata rapi.',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: WOrganiceColors.ink,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                      ),
                      const SizedBox(height: WOrganiceSpacing.xs),
                      Text(
                        _getGreeting(),
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color: WOrganiceColors.muted,
                            ),
                      ),
                      const SizedBox(height: WOrganiceSpacing.md),

                      _AdminStatsPanel(
                        activeEvents: _countActiveEvents(events),
                        thisMonth: _countThisMonth(events),
                        waitingConfirmation:
                            _countWaitingConfirmation(events),
                      ),

                      const SizedBox(height: WOrganiceSpacing.md),

                      AppSoftActionButton(
                        label: 'Kelola semua acara',
                        onPressed: () {
                          context.go('/admin/events');
                        },
                      ),

                      const SizedBox(height: WOrganiceSpacing.lg),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Acara berlangsung',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: WOrganiceColors.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Text(
                            '${dashboardEvents.length} acara',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: WOrganiceColors.muted,
                                ),
                          ),
                        ],
                      ),

                      const SizedBox(height: WOrganiceSpacing.md),

                      if (isLoading && events.isEmpty)
                        const _DashboardLoading(),

                      if (!isLoading && errorMessage != null)
                        _DashboardError(
                          message: errorMessage,
                          onRetry: () {
                            context.read<EventProvider>().loadEvents();
                            context.read<ClientProvider>().loadClients();
                          },
                        ),

                      if (!isLoading &&
                          errorMessage == null &&
                          dashboardEvents.isEmpty)
                        const _DashboardEmpty(),

                      if (errorMessage == null)
                        for (final event in dashboardEvents)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: WOrganiceSpacing.md,
                            ),
                            child: _AdminEventCard(
                              event: event,
                              client: _findClient(
                                clients,
                                event.clientId,
                              ),
                              dateText: _formatSchedule(event),
                              statusLabel:
                                  _getStatusLabel(event.status as String),
                              statusColor:
                                  _getStatusColor(event.status as String),
                              onDetailTap: () {
                                context.go(
                                  '/admin/events/${event.eventId}/edit',
                                );
                              },
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        currentIndex: _selectedIndex,
        onTap: _handleNavTap,
      ),
    );
  }
}

class _AdminStatsPanel extends StatelessWidget {
  final int activeEvents;
  final int thisMonth;
  final int waitingConfirmation;

  const _AdminStatsPanel({
    required this.activeEvents,
    required this.thisMonth,
    required this.waitingConfirmation,
  });

  String _formatCount(int value) {
    return value.toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: WOrganiceColors.pale,
      padding: const EdgeInsets.symmetric(
        horizontal: WOrganiceSpacing.md,
        vertical: WOrganiceSpacing.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatColumn(
              value: _formatCount(activeEvents),
              label: 'Acara aktif',
            ),
          ),
          Expanded(
            child: _StatColumn(
              value: _formatCount(thisMonth),
              label: 'Bulan ini',
            ),
          ),
          Expanded(
            child: _StatColumn(
              value: _formatCount(waitingConfirmation),
              label: 'Menunggu konfirmasi',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;

  const _StatColumn({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: WOrganiceColors.primary,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: WOrganiceSpacing.xxs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: WOrganiceColors.muted,
              ),
        ),
      ],
    );
  }
}

class _AdminEventCard extends StatelessWidget {
  final Event event;
  final Client? client;
  final String dateText;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onDetailTap;

  const _AdminEventCard({
    required this.event,
    required this.client,
    required this.dateText,
    required this.statusLabel,
    required this.statusColor,
    required this.onDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            client?.namaPasangan ?? 'Klien tidak ditemukan',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 17,
                color: WOrganiceColors.muted,
              ),
              const SizedBox(width: WOrganiceSpacing.xs),
              Expanded(
                child: Text(
                  dateText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: WOrganiceColors.muted,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 17,
                color: WOrganiceColors.muted,
              ),
              const SizedBox(width: WOrganiceSpacing.xs),
              Expanded(
                child: Text(
                  event.location,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: WOrganiceColors.muted,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: WOrganiceSpacing.md),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  statusLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              TextButton.icon(
                onPressed: onDetailTap,
                icon: const Icon(Icons.arrow_forward, size: 16),
                iconAlignment: IconAlignment.end,
                label: const Text('Lihat detail'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _DashboardEmpty extends StatelessWidget {
  const _DashboardEmpty();

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        children: [
          const Icon(
            Icons.event_note_outlined,
            size: 42,
            color: WOrganiceColors.muted,
          ),
          const SizedBox(height: WOrganiceSpacing.sm),
          Text(
            'Belum ada acara aktif',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Text(
            'Acara yang telah dibuat akan muncul di sini.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
        ],
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DashboardError({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 36,
            color: WOrganiceColors.error,
          ),
          const SizedBox(height: WOrganiceSpacing.sm),
          Text(
            'Gagal memuat data acara',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.md),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
