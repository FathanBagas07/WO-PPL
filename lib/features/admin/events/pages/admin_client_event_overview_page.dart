
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:worganice/app/app_theme.dart';
import 'package:worganice/domain/entities/event.dart';
import 'package:worganice/domain/entities/client.dart';

import 'package:worganice/features/admin/events/providers/event_provider.dart';
import 'package:worganice/features/admin/clients/providers/client_provider.dart';

import 'package:worganice/features/widgets/home/app_home_header.dart';
import 'package:worganice/features/widgets/home/app_bottom_nav_bar.dart';
import 'package:worganice/features/widgets/home/app_surface_card.dart';
import 'package:worganice/features/widgets/home/app_soft_action_button.dart';

class AdminClientEventOverviewPage extends StatefulWidget {
  final String eventId;

  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;
  final VoidCallback? onEditTap;

  const AdminClientEventOverviewPage({
    super.key,
    required this.eventId,
    this.currentNavIndex = 1,
    this.onNavTap,
    this.onEditTap,
  });

  @override
  State<AdminClientEventOverviewPage> createState() =>
      _AdminClientEventOverviewPageState();
}

class _AdminClientEventOverviewPageState
    extends State<AdminClientEventOverviewPage> {
  Event? _event;
  Client? _client;

  bool _isLoading = true;
  String? _errorMessage;

  late int _selectedNavIndex;

  int _loadRequestId = 0;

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

    _selectedNavIndex = widget.currentNavIndex;
    _loadData();
  }

  @override
  void didUpdateWidget(
    covariant AdminClientEventOverviewPage oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentNavIndex != widget.currentNavIndex) {
      _selectedNavIndex = widget.currentNavIndex;
    }

    if (oldWidget.eventId != widget.eventId) {
      _loadData();
    }
  }

  // ============================================================
  // LOAD EVENT AND CLIENT DATA
  // ============================================================

  Future<void> _loadData() async {
    final requestId = ++_loadRequestId;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _event = null;
      _client = null;
    });

    try {
      final eventProvider = context.read<EventProvider>();
      final clientProvider = context.read<ClientProvider>();

      // 1. Retrieve event from Firestore.
      final event = await eventProvider.getEventById(widget.eventId);

      if (event == null) {
        throw Exception('Data acara tidak ditemukan.');
      }

      // 2. Ensure client data is loaded.
      await clientProvider.loadClients();

      // 3. Find client using the event's clientId.
      Client? matchedClient;

      for (final client in clientProvider.clients) {
        if (client.clientId == event.clientId) {
          matchedClient = client;
          break;
        }
      }

      if (!mounted || requestId != _loadRequestId) {
        return;
      }

      setState(() {
        _event = event;
        _client = matchedClient;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _loadRequestId) {
        return;
      }

      setState(() {
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  void _handleNavigation(int index) {
    setState(() {
      _selectedNavIndex = index;
    });

    if (widget.onNavTap != null) {
      widget.onNavTap!(index);
      return;
    }

    switch (index) {
      case 0:
        context.go('/admin');
        break;
      case 1:
        // Already on the client section.
        break;
      case 4:
        context.go('/admin/events');
        break;
    }
  }

  void _handleEdit() {
    if (widget.onEditTap != null) {
      widget.onEditTap!();
      return;
    }

    final event = _event;

    if (event == null) return;

    context.go('/admin/events/${event.eventId}/edit');
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WOrganiceColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const AppHomeHeader(
              subtitle: 'RUANG ADMIN WO',
            ),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        currentIndex: _selectedNavIndex,
        onTap: _handleNavigation,
      ),
    );
  }

  // ============================================================
  // CONTENT STATE
  // ============================================================

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: WOrganiceColors.primary,
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState(
        message: _errorMessage!,
      );
    }

    if (_event == null) {
      return _buildErrorState(
        message: 'Data acara tidak tersedia.',
      );
    }

    return _buildOverview(_event!);
  }

  Widget _buildErrorState({String? message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(
          WOrganiceSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: WOrganiceColors.error,
            ),
            const SizedBox(
              height: WOrganiceSpacing.md,
            ),
            Text(
              message ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: WOrganiceColors.muted,
                  ),
            ),
            const SizedBox(
              height: WOrganiceSpacing.md,
            ),
            AppSoftActionButton(
              label: 'Coba lagi',
              onPressed: _loadData,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EVENT OVERVIEW
  // ============================================================

  Widget _buildOverview(Event event) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        WOrganiceSpacing.lg,
        WOrganiceSpacing.md,
        WOrganiceSpacing.lg,
        WOrganiceSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageTitle(),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          _buildEventInformation(event),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          _buildScheduleCard(event),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          _buildLocationCard(event),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          _buildNotesCard(event),
          const SizedBox(
            height: WOrganiceSpacing.lg,
          ),
          AppSoftActionButton(
            label: 'Edit informasi acara',
            onPressed: _handleEdit,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PAGE TITLE
  // ============================================================

  Widget _buildPageTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _client?.namaPasangan ?? 'Klien tidak ditemukan',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: WOrganiceColors.ink,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(
          height: WOrganiceSpacing.xs,
        ),
        Text(
          'Detail acara pernikahan',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: WOrganiceColors.muted,
              ),
        ),
      ],
    );
  }

  // ============================================================
  // EVENT INFORMATION
  // ============================================================

  Widget _buildEventInformation(Event event) {
    return AppSurfaceCard(
      backgroundColor: WOrganiceColors.white,
      padding: const EdgeInsets.all(
        WOrganiceSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi acara',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          _InformationRow(
            icon: Icons.calendar_today_outlined,
            label: 'Tanggal acara',
            value: _formatDate(event.eventDate),
          ),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          _InformationRow(
            icon: Icons.access_time_outlined,
            label: 'Waktu acara',
            value: '${event.startTime} – ${event.endTime} WIB',
          ),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          _InformationRow(
            icon: Icons.location_on_outlined,
            label: 'Lokasi',
            value: event.location,
          ),
          const SizedBox(
            height: WOrganiceSpacing.md,
          ),
          Row(
            children: [
              const Icon(
                Icons.flag_outlined,
                size: 20,
                color: WOrganiceColors.muted,
              ),
              const SizedBox(
                width: WOrganiceSpacing.sm,
              ),
              Expanded(
                child: Text(
                  'Status acara',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: WOrganiceColors.muted,
                      ),
                ),
              ),
              _StatusLabel(
                status: event.status,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SCHEDULE
  // ============================================================

  Widget _buildScheduleCard(Event event) {
    return AppSurfaceCard(
      backgroundColor: WOrganiceColors.pale,
      padding: const EdgeInsets.all(
        WOrganiceSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jadwal acara',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: WOrganiceColors.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(
            height: WOrganiceSpacing.sm,
          ),
          Text(
            _formatDate(event.eventDate),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(
            height: WOrganiceSpacing.xs,
          ),
          Text(
            '${event.startTime} – ${event.endTime} WIB',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOCATION
  // ============================================================

  Widget _buildLocationCard(Event event) {
    return AppSurfaceCard(
      backgroundColor: WOrganiceColors.white,
      padding: const EdgeInsets.all(
        WOrganiceSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lokasi acara',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(
            height: WOrganiceSpacing.sm,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: WOrganiceColors.primary,
              ),
              const SizedBox(
                width: WOrganiceSpacing.sm,
              ),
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
        ],
      ),
    );
  }

  // ============================================================
  // NOTES
  // ============================================================

  Widget _buildNotesCard(Event event) {
    final hasNotes = event.notes.trim().isNotEmpty;

    return AppSurfaceCard(
      backgroundColor: WOrganiceColors.white,
      padding: const EdgeInsets.all(
        WOrganiceSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan acara',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(
            height: WOrganiceSpacing.sm,
          ),
          Text(
            hasNotes
                ? event.notes
                : 'Belum ada catatan untuk acara ini.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: hasNotes
                      ? WOrganiceColors.ink
                      : WOrganiceColors.muted,
                ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DATE FORMATTING
  // ============================================================

  String _formatDate(DateTime date) {
    const monthNames = [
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

    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }
}

// ============================================================
// INFORMATION ROW
// ============================================================

class _InformationRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InformationRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: WOrganiceColors.muted,
        ),
        const SizedBox(
          width: WOrganiceSpacing.sm,
        ),
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
        ),
        const SizedBox(
          width: WOrganiceSpacing.sm,
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// EVENT STATUS LABEL
// ============================================================

class _StatusLabel extends StatelessWidget {
  final EventStatus status;

  const _StatusLabel({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      EventStatus.planned => (
          'Direncanakan',
          WOrganiceColors.warn,
        ),
      EventStatus.confirmed => (
          'Dikonfirmasi',
          WOrganiceColors.sage,
        ),
      EventStatus.completed => (
          'Selesai',
          WOrganiceColors.primary,
        ),
      EventStatus.cancelled => (
          'Dibatalkan',
          WOrganiceColors.error,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WOrganiceSpacing.sm,
        vertical: WOrganiceSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
