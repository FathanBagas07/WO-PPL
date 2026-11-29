import 'package:material_ui/material_ui.dart';

import '../../../app/app_theme.dart';
import '../../widgets/home/app_bottom_nav_bar.dart';
import '../../widgets/home/app_home_header.dart';
import '../../widgets/home/app_soft_action_button.dart';
import '../../widgets/home/app_surface_card.dart';
import '../../widgets/worganice_logo.dart';

class ClientHomePage extends StatefulWidget {
  final String clientGreeting;
  final String coupleTitle;
  final String dateAndCountdown;
  final String venueName;
  final String timeRange;
  final String accessBadgeLabel;
  final int progressPercent;
  final String completedTasksSummary;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;
  final VoidCallback? onPackageAndEstimateTap;
  final VoidCallback? onEventPartnersTap;
  final VoidCallback? onLogoutTap;

  const ClientHomePage({
    super.key,
    this.clientGreeting = 'Selamat datang, Alya & Raka',
    this.coupleTitle = 'Alya & Raka',
    this.dateAndCountdown = '22 November 2026 · 20 hari lagi',
    this.venueName = 'Grand Ballroom, Medan',
    this.timeRange = '09.00–14.00 WIB',
    this.accessBadgeLabel = 'Baca saja',
    this.progressPercent = 75,
    this.completedTasksSummary = '3 dari 4 tugas selesai',
    this.currentNavIndex = 0,
    this.onNavTap,
    this.onPackageAndEstimateTap,
    this.onEventPartnersTap,
    this.onLogoutTap,
  });

  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  static const _navItems = [
    'Acara',
    'Paket',
    'Persiapan',
    'Vendor',
  ];

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.currentNavIndex;
  }

  @override
  void didUpdateWidget(covariant ClientHomePage oldWidget) {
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
    final progress = widget.progressPercent.clamp(0, 100);
    final progressRatio = progress / 100.0;

    return Scaffold(
      backgroundColor: WOrganiceColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            AppHomeHeader(
              subtitle: 'RUANG KLIEN · BACA SAJA',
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
                      'Menuju hari bahagia',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: WOrganiceColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: WOrganiceSpacing.xxs),
                    Text(
                      widget.clientGreeting,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: WOrganiceColors.muted,
                          ),
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),
                    const Center(
                      child: WOrganiceLogo(size: 92),
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),
                    _ClientEventCard(
                      coupleTitle: widget.coupleTitle,
                      dateAndCountdown: widget.dateAndCountdown,
                      venueName: widget.venueName,
                      timeRange: widget.timeRange,
                      badgeLabel: widget.accessBadgeLabel,
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),
                    _ClientProgressCard(
                      percent: progress,
                      ratio: progressRatio,
                      tasksSummary: widget.completedTasksSummary,
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),
                    AppSoftActionButton(
                      label: 'Lihat paket & estimasi',
                      onPressed: widget.onPackageAndEstimateTap,
                    ),
                    const SizedBox(height: WOrganiceSpacing.sm),
                    AppSoftActionButton(
                      label: 'Lihat partner acara',
                      onPressed: widget.onEventPartnersTap,
                    ),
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

class _ClientEventCard extends StatelessWidget {
  final String coupleTitle;
  final String dateAndCountdown;
  final String venueName;
  final String timeRange;
  final String badgeLabel;

  const _ClientEventCard({
    required this.coupleTitle,
    required this.dateAndCountdown,
    required this.venueName,
    required this.timeRange,
    required this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            coupleTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          _EventInformationRow(
            icon: Icons.calendar_today_outlined,
            text: dateAndCountdown,
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          _EventInformationRow(
            icon: Icons.location_on_outlined,
            text: venueName,
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          _EventInformationRow(
            icon: Icons.access_time,
            text: timeRange,
          ),
          const SizedBox(height: WOrganiceSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: WOrganiceSpacing.sm,
              vertical: WOrganiceSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: WOrganiceColors.sageBg,
              borderRadius: BorderRadius.circular(
                WOrganiceSpacing.controlRadius,
              ),
            ),
            child: Text(
              badgeLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: WOrganiceColors.sage,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventInformationRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EventInformationRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: WOrganiceColors.muted,
        ),
        const SizedBox(width: WOrganiceSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
        ),
      ],
    );
  }
}

class _ClientProgressCard extends StatelessWidget {
  final int percent;
  final double ratio;
  final String tasksSummary;

  const _ClientProgressCard({
    required this.percent,
    required this.ratio,
    required this.tasksSummary,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      backgroundColor: WOrganiceColors.pale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Persiapan $percent%',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: WOrganiceColors.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8,
              width: double.infinity,
              child: LinearProgressIndicator(
                value: ratio,
                backgroundColor: WOrganiceColors.primary.withValues(
                  alpha: 0.14,
                ),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  WOrganiceColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: WOrganiceSpacing.sm),
          Text(
            tasksSummary,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
        ],
      ),
    );
  }
}