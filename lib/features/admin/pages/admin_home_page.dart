import 'package:material_ui/material_ui.dart';

import '../../../app/app_theme.dart';
import '../../widgets/home/app_bottom_nav_bar.dart';
import '../../widgets/home/app_home_header.dart';
import '../../widgets/home/app_soft_action_button.dart';
import '../../widgets/home/app_surface_card.dart';

class AdminEventSummaryItem {
  final String id;
  final String coupleName;
  final String scheduleAndVenue;
  final String progressText;
  final String statusLabel;

  const AdminEventSummaryItem({
    required this.id,
    required this.coupleName,
    required this.scheduleAndVenue,
    required this.progressText,
    required this.statusLabel,
  });
}

class AdminHomePage extends StatefulWidget {
  final String adminGreeting;
  final String activeEventsCount;
  final String thisMonthCount;
  final String urgentCount;
  final List<AdminEventSummaryItem> events;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;
  final VoidCallback? onSearchFilterTap;
  final ValueChanged<AdminEventSummaryItem>? onEventDetailTap;
  final VoidCallback? onLogoutTap;

  const AdminHomePage({
    super.key,
    this.adminGreeting = 'Selamat pagi, Admin WO',
    this.activeEventsCount = '08',
    this.thisMonthCount = '03',
    this.urgentCount = '05',
    this.events = const [
      AdminEventSummaryItem(
        id: 'EVT-001',
        coupleName: 'Alya & Raka',
        scheduleAndVenue: '22 Nov 2026 · Grand Ballroom',
        progressText: 'Persiapan 75%',
        statusLabel: 'Persiapan',
      ),
      AdminEventSummaryItem(
        id: 'EVT-002',
        coupleName: 'Nadia & Ilham',
        scheduleAndVenue: '28 Nov 2026 · Garden Hall',
        progressText: 'Persiapan 50%',
        statusLabel: 'Persiapan',
      ),
    ],
    this.currentNavIndex = 0,
    this.onNavTap,
    this.onSearchFilterTap,
    this.onEventDetailTap,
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

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.currentNavIndex;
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

  @override
  Widget build(BuildContext context) {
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
              child: SingleChildScrollView(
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
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: WOrganiceColors.ink,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                    ),
                    const SizedBox(height: WOrganiceSpacing.xs),
                    Text(
                      widget.adminGreeting,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: WOrganiceColors.muted,
                          ),
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),
                    _AdminStatsPanel(
                      activeEvents: widget.activeEventsCount,
                      thisMonth: widget.thisMonthCount,
                      urgent: widget.urgentCount,
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),
                    AppSoftActionButton(
                      label: 'Cari & filter acara',
                      onPressed: widget.onSearchFilterTap,
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),
                    for (final event in widget.events) ...[
                      _AdminEventCard(
                        event: event,
                        onDetailTap: widget.onEventDetailTap == null
                            ? null
                            : () => widget.onEventDetailTap!(event),
                      ),
                      const SizedBox(height: WOrganiceSpacing.md),
                    ],
                  ],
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
  final String activeEvents;
  final String thisMonth;
  final String urgent;

  const _AdminStatsPanel({
    required this.activeEvents,
    required this.thisMonth,
    required this.urgent,
  });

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
              value: activeEvents,
              label: 'Acara aktif',
            ),
          ),
          Expanded(
            child: _StatColumn(
              value: thisMonth,
              label: 'Bulan ini',
            ),
          ),
          Expanded(
            child: _StatColumn(
              value: urgent,
              label: 'Mendesak',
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
  final AdminEventSummaryItem event;
  final VoidCallback? onDetailTap;

  const _AdminEventCard({
    required this.event,
    this.onDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.coupleName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Text(
            event.scheduleAndVenue,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            event.progressText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: WOrganiceColors.sage,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                event.statusLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: WOrganiceColors.sage,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          TextButton.icon(
            onPressed: onDetailTap,
            icon: const Icon(Icons.arrow_forward, size: 16),
            iconAlignment: IconAlignment.end,
            label: const Text('Lihat detail'),
          ),
        ],
      ),
    );
  }
}