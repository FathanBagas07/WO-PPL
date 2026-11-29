
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/app_theme.dart';
import '../../../widgets/home/app_bottom_nav_bar.dart';
import '../../../widgets/home/app_home_header.dart';
import '../../../widgets/home/app_surface_card.dart';

class AdminConfirmChangePage extends StatefulWidget {
  final String subtitleContext;

  final String oldDate;
  final String newDate;

  final String oldLocation;
  final String newLocation;

  final String? oldStartTime;
  final String? newStartTime;

  final String? oldEndTime;
  final String? newEndTime;

  final String? oldStatus;
  final String? newStatus;

  final String? oldNotes;
  final String? newNotes;

  final String noticeMessage;

  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;

  final Future<void> Function() onConfirmSaveTap;
  final VoidCallback? onBackToFormTap;

  const AdminConfirmChangePage({
    super.key,
    required this.subtitleContext,
    required this.oldDate,
    required this.newDate,
    required this.oldLocation,
    required this.newLocation,
    required this.onConfirmSaveTap,
    this.oldStartTime,
    this.newStartTime,
    this.oldEndTime,
    this.newEndTime,
    this.oldStatus,
    this.newStatus,
    this.oldNotes,
    this.newNotes,
    this.noticeMessage =
        'Pastikan pasangan dan vendor telah diinformasikan '
        'mengenai perubahan jadwal atau lokasi acara.',
    this.currentNavIndex = 4,
    this.onNavTap,
    this.onBackToFormTap,
  });

  @override
  State<AdminConfirmChangePage> createState() =>
      _AdminConfirmChangePageState();
}

class _AdminConfirmChangePageState
    extends State<AdminConfirmChangePage> {
  static const _navItems = [
    'Beranda',
    'Klien',
    'Paket',
    'Vendor',
    'Jadwal',
  ];

  late int _selectedNavIndex;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedNavIndex = widget.currentNavIndex;
  }

  @override
  void didUpdateWidget(
    covariant AdminConfirmChangePage oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentNavIndex != widget.currentNavIndex) {
      _selectedNavIndex = widget.currentNavIndex;
    }
  }

  // ============================================================
  // STATUS FORMATTING
  // ============================================================

  String _formatStatus(String status) {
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
        return status;
    }
  }

  // ============================================================
  // CHANGE DETECTION
  // ============================================================

  bool get _hasChanges {
    final dateChanged = widget.oldDate != widget.newDate;

    final locationChanged =
        widget.oldLocation != widget.newLocation;

    final startTimeChanged =
        widget.oldStartTime != widget.newStartTime;

    final endTimeChanged =
        widget.oldEndTime != widget.newEndTime;

    final statusChanged =
        widget.oldStatus != widget.newStatus;

    final notesChanged =
        widget.oldNotes != widget.newNotes;

    return dateChanged ||
        locationChanged ||
        startTimeChanged ||
        endTimeChanged ||
        statusChanged ||
        notesChanged;
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  void _handleNavigation(int index) {
    setState(() => _selectedNavIndex = index);

    if (widget.onNavTap != null) {
      widget.onNavTap!(index);
      return;
    }

    switch (index) {
      case 0:
        context.go('/admin');
        break;
      case 1:
        context.go('/admin/clients');
        break;
      case 4:
        context.go('/admin/events');
        break;
    }
  }

  void _backToForm() {
    if (_isSaving) return;

    if (widget.onBackToFormTap != null) {
      widget.onBackToFormTap!();
      return;
    }

    context.pop();
  }

  // ============================================================
  // SAVE CONFIRMATION
  // ============================================================

  Future<void> _confirmSave() async {
    if (_isSaving || !_hasChanges) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await widget.onConfirmSaveTap();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error is StateError
            ? error.message.toString()
            : 'Perubahan gagal disimpan. Silakan coba kembali.';

        _isSaving = false;
      });
    }
  }

  // ============================================================
  // CHANGE ROW
  // ============================================================

  Widget _buildChangeRow({
    required String label,
    required String oldValue,
    required String newValue,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: WOrganiceSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: WOrganiceColors.muted,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  oldValue.isEmpty ? 'Tidak ada' : oldValue,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: WOrganiceColors.muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: WOrganiceSpacing.sm,
                ),
                child: Icon(
                  Icons.arrow_forward,
                  size: 17,
                  color: WOrganiceColors.primary,
                ),
              ),
              Expanded(
                child: Text(
                  newValue.isEmpty ? 'Tidak ada' : newValue,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: WOrganiceColors.ink,
                        fontWeight: FontWeight.w600,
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
  // CHANGE ROWS
  // ============================================================

  List<Widget> _buildChangeRows() {
    final rows = <Widget>[];

    if (widget.oldDate != widget.newDate) {
      rows.add(
        _buildChangeRow(
          label: 'Tanggal acara',
          oldValue: widget.oldDate,
          newValue: widget.newDate,
        ),
      );
    }

    if (widget.oldStartTime != widget.newStartTime) {
      rows.add(
        _buildChangeRow(
          label: 'Jam mulai',
          oldValue: widget.oldStartTime ?? '',
          newValue: widget.newStartTime ?? '',
        ),
      );
    }

    if (widget.oldEndTime != widget.newEndTime) {
      rows.add(
        _buildChangeRow(
          label: 'Jam selesai',
          oldValue: widget.oldEndTime ?? '',
          newValue: widget.newEndTime ?? '',
        ),
      );
    }

    if (widget.oldLocation != widget.newLocation) {
      rows.add(
        _buildChangeRow(
          label: 'Lokasi acara',
          oldValue: widget.oldLocation,
          newValue: widget.newLocation,
        ),
      );
    }

    if (widget.oldStatus != widget.newStatus) {
      rows.add(
        _buildChangeRow(
          label: 'Status acara',
          oldValue: _formatStatus(widget.oldStatus ?? ''),
          newValue: _formatStatus(widget.newStatus ?? ''),
        ),
      );
    }

    if (widget.oldNotes != widget.newNotes) {
      rows.add(
        _buildChangeRow(
          label: 'Catatan acara',
          oldValue: widget.oldNotes ?? '',
          newValue: widget.newNotes ?? '',
        ),
      );
    }

    return rows;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final changeRows = _buildChangeRows();

    return Scaffold(
      backgroundColor: WOrganiceColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const AppHomeHeader(
              subtitle: 'RUANG ADMIN WO',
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
                      'Konfirmasi perubahan',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            color: WOrganiceColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: WOrganiceSpacing.xs),
                    Text(
                      widget.subtitleContext,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: WOrganiceColors.muted,
                          ),
                    ),
                    const SizedBox(height: WOrganiceSpacing.md),

                    AppSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Periksa perubahan acara',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: WOrganiceColors.ink,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: WOrganiceSpacing.md),

                          if (changeRows.isEmpty)
                            Text(
                              'Tidak ada perubahan data acara.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: WOrganiceColors.muted,
                                  ),
                            )
                          else
                            ...changeRows,
                        ],
                      ),
                    ),

                    const SizedBox(height: WOrganiceSpacing.md),

                    AppSurfaceCard(
                      backgroundColor: WOrganiceColors.pale,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: WOrganiceColors.primary,
                          ),
                          const SizedBox(width: WOrganiceSpacing.sm),
                          Expanded(
                            child: Text(
                              widget.noticeMessage,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: WOrganiceColors.muted,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: WOrganiceSpacing.md),
                      AppSurfaceCard(
                        backgroundColor: WOrganiceColors.pale,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: WOrganiceColors.error,
                            ),
                            const SizedBox(width: WOrganiceSpacing.sm),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: WOrganiceColors.error,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: WOrganiceSpacing.lg),

                    SizedBox(
                      width: double.infinity,
                      height: WOrganiceSpacing.minTouchTarget,
                      child: ElevatedButton(
                        onPressed: _hasChanges && !_isSaving
                            ? _confirmSave
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: WOrganiceColors.primary,
                          foregroundColor: WOrganiceColors.white,
                          disabledBackgroundColor: WOrganiceColors.line,
                          disabledForegroundColor: WOrganiceColors.muted,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              WOrganiceSpacing.controlRadius,
                            ),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: WOrganiceColors.white,
                                ),
                              )
                            : Text(
                                'Konfirmasi & simpan',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: WOrganiceColors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                      ),
                    ),

                    const SizedBox(height: WOrganiceSpacing.sm),

                    SizedBox(
                      width: double.infinity,
                      height: WOrganiceSpacing.minTouchTarget,
                      child: OutlinedButton(
                        onPressed: _isSaving ? null : _backToForm,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: WOrganiceColors.pale,
                          foregroundColor: WOrganiceColors.primary,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              WOrganiceSpacing.controlRadius,
                            ),
                          ),
                        ),
                        child: Text(
                          'Kembali ke form',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                color: WOrganiceColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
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
        currentIndex: _selectedNavIndex,
        onTap: _handleNavigation,
      ),
    );
  }
}
