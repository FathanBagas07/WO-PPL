
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_theme.dart';
import '../../../../domain/entities/event.dart';

import 'package:worganice/features/admin/clients/providers/client_provider.dart';
import 'package:worganice/features/admin/events/providers/event_provider.dart';

import '../../../widgets/home/app_bottom_nav_bar.dart';
import '../../../widgets/home/app_home_header.dart';
import '../../../widgets/home/app_soft_action_button.dart';
import '../../../widgets/home/app_surface_card.dart';

import 'admin_confirm_change_page.dart';

class AdminWeddingEventDetailPage extends StatefulWidget {
  final String? eventId;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;

  const AdminWeddingEventDetailPage({
    super.key,
    this.eventId,
    this.currentNavIndex = 4,
    this.onNavTap,
  });

  bool get isEditMode => eventId != null;

  @override
  State<AdminWeddingEventDetailPage> createState() =>
      _AdminWeddingEventDetailPageState();
}

class _AdminWeddingEventDetailPageState
    extends State<AdminWeddingEventDetailPage> {
  static const List<String> _navItems = [
    'Beranda',
    'Klien',
    'Paket',
    'Vendor',
    'Jadwal',
  ];

  final _formKey = GlobalKey<FormState>();

  final _locationController = TextEditingController();
  final _notesController = TextEditingController();

  Future<Event?>? _eventFuture;

  Event? _originalEvent;

  bool _formInitialized = false;
  bool _isSubmitting = false;

  String? _selectedClientId;
  DateTime? _selectedDate;
  TimeOfDay? _selectedStartTime;
  TimeOfDay? _selectedEndTime;

  EventStatus _selectedStatus = EventStatus.planned;

  @override
  void initState() {
    super.initState();

    if (widget.isEditMode) {
      _loadEvent();
    }
  }

  @override
  void didUpdateWidget(covariant AdminWeddingEventDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.eventId != widget.eventId) {
      _resetForm();

      if (widget.isEditMode) {
        _loadEvent();
      } else {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadEvent() {
    _eventFuture = context.read<EventProvider>().getEventById(
          widget.eventId!,
        );
  }

  void _resetForm() {
    _originalEvent = null;
    _formInitialized = false;

    _selectedClientId = null;
    _selectedDate = null;
    _selectedStartTime = null;
    _selectedEndTime = null;
    _selectedStatus = EventStatus.planned;

    _locationController.clear();
    _notesController.clear();
  }

  // ============================================================
  // FORM INITIALIZATION
  // ============================================================

  void _initializeEditForm(Event event) {
    if (_formInitialized) return;

    _originalEvent = event;

    _selectedDate = event.eventDate;
    _selectedStartTime = _parseTime(event.startTime);
    _selectedEndTime = _parseTime(event.endTime);
    _selectedStatus = event.status;

    _locationController.text = event.location;
    _notesController.text = event.notes;

    _formInitialized = true;
  }

  TimeOfDay? _parseTime(String value) {
    final match = RegExp(
      r'^([01]\d|2[0-3]):([0-5]\d)$',
    ).firstMatch(value);

    if (match == null) return null;

    return TimeOfDay(
      hour: int.parse(match.group(1)!),
      minute: int.parse(match.group(2)!),
    );
  }

  // ============================================================
  // CLIENT
  // ============================================================

  String _getClientName(ClientProvider provider, String clientId) {
    for (final client in provider.clients) {
      if (client.clientId == clientId) {
        return client.namaPasangan;
      }
    }

    return provider.isLoading
        ? 'Memuat data klien...'
        : 'Data klien tidak ditemukan';
  }

  Widget _buildClientDropdown(ClientProvider provider) {
    final activeClients = provider.clients
        .where((client) => client.isActive)
        .toList();

    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(
          vertical: WOrganiceSpacing.md,
        ),
        child: Center(
          child: CircularProgressIndicator(
            color: WOrganiceColors.primary,
          ),
        ),
      );
    }

    if (activeClients.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(WOrganiceSpacing.md),
        decoration: BoxDecoration(
          color: WOrganiceColors.pale,
          borderRadius: BorderRadius.circular(
            WOrganiceSpacing.controlRadius,
          ),
        ),
        child: Text(
          'Belum ada klien aktif yang dapat dipilih.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: WOrganiceColors.muted,
              ),
        ),
      );
    }

    return _DetailFieldContainer(
      label: 'Pilih klien *',
      child: DropdownButtonFormField<String>(
        initialValue: _selectedClientId,
        isExpanded: true,
        decoration: _inputDecoration(
          prefixIcon: Icons.people_outline,
        ),
        hint: const Text('Pilih klien'),
        items: activeClients.map((client) {
          return DropdownMenuItem<String>(
            value: client.clientId,
            child: Text(
              client.namaPasangan,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: _isSubmitting
            ? null
            : (value) {
                setState(() {
                  _selectedClientId = value;
                });
              },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Klien wajib dipilih.';
          }

          return null;
        },
      ),
    );
  }

  // ============================================================
  // DATE PICKER
  // ============================================================

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal acara',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (selected == null || !mounted) return;

    setState(() {
      _selectedDate = DateTime(
        selected.year,
        selected.month,
        selected.day,
      );
    });
  }

  // ============================================================
  // TIME PICKER
  // ============================================================

  Future<void> _selectStartTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedStartTime ??
          const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Pilih jam mulai',
    );

    if (selected == null || !mounted) return;

    setState(() {
      _selectedStartTime = selected;
    });
  }

  Future<void> _selectEndTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedEndTime ??
          const TimeOfDay(hour: 14, minute: 0),
      helpText: 'Pilih jam selesai',
    );

    if (selected == null || !mounted) return;

    setState(() {
      _selectedEndTime = selected;
    });
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Pilih waktu';

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  String _timeToString(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  int _timeToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  // ============================================================
  // DATE FORMATTING
  // ============================================================

  String _formatDate(DateTime? date) {
    if (date == null) return 'Pilih tanggal';

    const months = [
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // ============================================================
  // STATUS
  // ============================================================

  String _statusLabel(EventStatus status) {
    return switch (status) {
      EventStatus.planned => 'Direncanakan',
      EventStatus.confirmed => 'Dikonfirmasi',
      EventStatus.completed => 'Selesai',
      EventStatus.cancelled => 'Dibatalkan',
    };
  }

  // ============================================================
  // CHANGE DETECTION
  // ============================================================

  bool _hasImportantChanges(Event original, Event updated) {
    final dateChanged =
        original.eventDate.year != updated.eventDate.year ||
        original.eventDate.month != updated.eventDate.month ||
        original.eventDate.day != updated.eventDate.day;

    return dateChanged ||
        original.startTime != updated.startTime ||
        original.endTime != updated.endTime ||
        original.location != updated.location ||
        original.status != updated.status ||
        original.notes != updated.notes;
  }

  // ============================================================
  // VALIDATION
  // ============================================================

  bool _validateEventTime() {
    if (_selectedStartTime == null || _selectedEndTime == null) {
      _showMessage('Jam mulai dan jam selesai wajib dipilih.');
      return false;
    }

    final startMinutes = _timeToMinutes(_selectedStartTime!);
    final endMinutes = _timeToMinutes(_selectedEndTime!);

    if (endMinutes <= startMinutes) {
      _showMessage(
        'Jam selesai harus lebih akhir daripada jam mulai.',
      );
      return false;
    }

    return true;
  }

  bool _validateCommonFields() {
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    if (_selectedDate == null) {
      _showMessage('Tanggal acara wajib dipilih.');
      return false;
    }

    return _validateEventTime();
  }

  // ============================================================
  // CREATE EVENT
  // ============================================================

  Future<void> _createEvent() async {
    final clientProvider = context.read<ClientProvider>();

    if (!_validateCommonFields()) return;

    if (_selectedClientId == null) {
      _showMessage('Silakan pilih klien terlebih dahulu.');
      return;
    }

    final selectedClient = clientProvider.clients.where(
      (client) => client.clientId == _selectedClientId,
    );

    if (selectedClient.isEmpty || !selectedClient.first.isActive) {
      _showMessage(
        'Klien tidak ditemukan atau sudah tidak aktif. '
        'Silakan pilih klien lain.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final success = await context.read<EventProvider>().createEvent(
          clientId: _selectedClientId!,
          eventDate: _selectedDate!,
          startTime: _timeToString(_selectedStartTime!),
          endTime: _timeToString(_selectedEndTime!),
          location: _locationController.text.trim(),
          notes: _notesController.text.trim(),
        );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (!success) {
      final errorMessage =
          context.read<EventProvider>().errorMessage ??
              'Gagal menyimpan acara. Silakan coba kembali.';

      _showMessage(errorMessage);
      return;
    }

    final clientName = selectedClient.first.namaPasangan;

    await _showSuccessSummary(
      clientName: clientName,
      isNewEvent: true,
    );
  }

  // ============================================================
  // UPDATE EVENT
  // ============================================================

  Future<void> _updateEvent() async {
    if (_originalEvent == null) return;

    if (!_validateCommonFields()) return;

    final originalEvent = _originalEvent!;

    final updatedEvent = Event(
      eventId: originalEvent.eventId,
      clientId: originalEvent.clientId,
      eventDate: _selectedDate!,
      startTime: _timeToString(_selectedStartTime!),
      endTime: _timeToString(_selectedEndTime!),
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
      status: _selectedStatus,
      createdAt: originalEvent.createdAt,
      updatedAt: DateTime.now(),
    );

    if (!_hasImportantChanges(originalEvent, updatedEvent)) {
      _showMessage('Tidak ada perubahan data acara.');
      return;
    }

    final clientName = _getClientName(
      context.read<ClientProvider>(),
      originalEvent.clientId,
    );

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (confirmationContext) {
          return AdminConfirmChangePage(
            subtitleContext: '$clientName · ${originalEvent.eventId}',
            oldDate: _formatDate(originalEvent.eventDate),
            newDate: _formatDate(updatedEvent.eventDate),
            oldLocation: originalEvent.location,
            newLocation: updatedEvent.location,
            oldStartTime: originalEvent.startTime,
            newStartTime: updatedEvent.startTime,
            oldEndTime: originalEvent.endTime,
            newEndTime: updatedEvent.endTime,
            oldStatus: originalEvent.status.name,
            newStatus: updatedEvent.status.name,
            oldNotes: originalEvent.notes,
            newNotes: updatedEvent.notes,
            onBackToFormTap: () {
              Navigator.of(confirmationContext).pop();
            },
            onConfirmSaveTap: () async {
              final success = await context
                  .read<EventProvider>()
                  .updateEvent(updatedEvent);

              if (!success) {
                throw StateError(
                  // ignore: use_build_context_synchronously
                  context.read<EventProvider>().errorMessage ??
                      'Gagal menyimpan perubahan acara.',
                );
              }

              if (!mounted) return;

              _originalEvent = updatedEvent;

              // ignore: use_build_context_synchronously
              Navigator.of(confirmationContext).pop();

              await _showSuccessSummary(
                clientName: clientName,
                isNewEvent: false,
              );
            },
          );
        },
      ),
    );
  }

  // ============================================================
  // SUCCESS SUMMARY
  // ============================================================

  Future<void> _showSuccessSummary({
    required String clientName,
    required bool isNewEvent,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: WOrganiceColors.white,
          title: Text(
            isNewEvent
                ? 'Acara berhasil dibuat'
                : 'Perubahan berhasil disimpan',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pasangan: $clientName'),
              const SizedBox(height: WOrganiceSpacing.sm),
              Text('Tanggal: ${_formatDate(_selectedDate)}'),
              Text(
                'Waktu: ${_timeToString(_selectedStartTime!)} - '
                '${_timeToString(_selectedEndTime!)}',
              ),
              Text(
                'Lokasi: ${_locationController.text.trim()}',
              ),
              Text(
                'Status: ${_statusLabel(_selectedStatus)}',
              ),
              if (_notesController.text.trim().isNotEmpty) ...[
                const SizedBox(height: WOrganiceSpacing.sm),
                Text(
                  'Catatan: ${_notesController.text.trim()}',
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Selesai'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (isNewEvent) {
      Navigator.of(context).maybePop();
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      prefixIcon: prefixIcon == null
          ? null
          : Icon(
              prefixIcon,
              color: WOrganiceColors.primary,
            ),
      filled: true,
      fillColor: WOrganiceColors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: WOrganiceSpacing.md,
        vertical: WOrganiceSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          WOrganiceSpacing.controlRadius,
        ),
        borderSide: const BorderSide(
          color: WOrganiceColors.line,
        ),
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
          width: 1.5,
        ),
      ),
    );
  }

  // ============================================================
  // FORM COMPONENTS
  // ============================================================

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return _DetailFieldContainer(
      label: label,
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: Icon(
            icon,
            color: WOrganiceColors.muted,
          ),
          filled: true,
          fillColor: WOrganiceColors.pale,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              WOrganiceSpacing.controlRadius,
            ),
            borderSide: BorderSide.none,
          ),
        ),
        child: Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: WOrganiceColors.ink,
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }

  Widget _buildPickerField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return _DetailFieldContainer(
      label: label,
      child: InkWell(
        onTap: _isSubmitting ? null : onTap,
        borderRadius: BorderRadius.circular(
          WOrganiceSpacing.controlRadius,
        ),
        child: InputDecorator(
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: WOrganiceColors.primary,
            ),
            suffixIcon: const Icon(
              Icons.arrow_drop_down,
              color: WOrganiceColors.muted,
            ),
            filled: true,
            fillColor: WOrganiceColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                WOrganiceSpacing.controlRadius,
              ),
              borderSide: const BorderSide(
                color: WOrganiceColors.line,
              ),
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
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.ink,
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    bool requiredField = false,
  }) {
    return _DetailFieldContainer(
      label: label,
      child: TextFormField(
        controller: controller,
        enabled: !_isSubmitting,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: WOrganiceColors.ink,
            ),
        decoration: _inputDecoration().copyWith(
          hintText: hint,
        ),
        validator: requiredField
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return '$label wajib diisi.';
                }

                return null;
              }
            : null,
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return _DetailFieldContainer(
      label: 'Status acara *',
      child: DropdownButtonFormField<EventStatus>(
        initialValue: _selectedStatus,
        isExpanded: true,
        decoration: _inputDecoration(),
        items: EventStatus.values.map((status) {
          return DropdownMenuItem<EventStatus>(
            value: status,
            child: Text(_statusLabel(status)),
          );
        }).toList(),
        onChanged: _isSubmitting
            ? null
            : (status) {
                if (status == null) return;

                setState(() {
                  _selectedStatus = status;
                });
              },
        validator: (value) {
          if (value == null) {
            return 'Status acara wajib dipilih.';
          }

          return null;
        },
      ),
    );
  }

  // ============================================================
  // EVENT FORM
  // ============================================================

  Widget _buildEventForm({
    ClientProvider? clientProvider,
    Event? event,
  }) {
    final isEditMode = widget.isEditMode;

    final clientName = isEditMode && event != null
        ? _getClientName(clientProvider!, event.clientId)
        : null;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEditMode
                ? 'Detail acara pernikahan'
                : 'Tambah acara pernikahan',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: WOrganiceColors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.xs),
          Text(
            isEditMode
                ? 'Perbarui informasi acara yang tersimpan.'
                : 'Lengkapi informasi acara untuk klien.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: WOrganiceColors.muted,
                ),
          ),
          const SizedBox(height: WOrganiceSpacing.lg),

          AppSurfaceCard(
            padding: const EdgeInsets.all(WOrganiceSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi acara',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: WOrganiceColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: WOrganiceSpacing.md),

                if (isEditMode)
                  _buildReadOnlyField(
                    label: 'Nama pasangan',
                    value: clientName ?? 'Memuat data klien...',
                    icon: Icons.people_outline,
                  )
                else
                  _buildClientDropdown(clientProvider!),

                const SizedBox(height: WOrganiceSpacing.md),

                _buildPickerField(
                  label: 'Tanggal acara *',
                  value: _formatDate(_selectedDate),
                  icon: Icons.calendar_month_outlined,
                  onTap: _selectDate,
                ),

                const SizedBox(height: WOrganiceSpacing.md),

                Row(
                  children: [
                    Expanded(
                      child: _buildPickerField(
                        label: 'Jam mulai *',
                        value: _formatTime(_selectedStartTime),
                        icon: Icons.access_time,
                        onTap: _selectStartTime,
                      ),
                    ),
                    const SizedBox(width: WOrganiceSpacing.sm),
                    Expanded(
                      child: _buildPickerField(
                        label: 'Jam selesai *',
                        value: _formatTime(_selectedEndTime),
                        icon: Icons.access_time_filled,
                        onTap: _selectEndTime,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: WOrganiceSpacing.md),

                _buildTextField(
                  label: 'Lokasi',
                  controller: _locationController,
                  hint: 'Masukkan lokasi acara',
                  requiredField: true,
                ),

                const SizedBox(height: WOrganiceSpacing.md),

                if (isEditMode)
                  _buildStatusDropdown()
                else
                  _buildReadOnlyField(
                    label: 'Status awal',
                    value: _statusLabel(EventStatus.planned),
                    icon: Icons.event_available_outlined,
                  ),

                const SizedBox(height: WOrganiceSpacing.md),

                _buildTextField(
                  label: 'Catatan',
                  controller: _notesController,
                  hint: 'Tambahkan catatan acara (opsional)',
                  maxLines: 4,
                ),
              ],
            ),
          ),

          const SizedBox(height: WOrganiceSpacing.lg),

          AppSoftActionButton(
            label: _isSubmitting
                ? 'Menyimpan...'
                : isEditMode
                    ? 'Simpan Perubahan'
                    : 'Simpan Acara',
            onPressed: _isSubmitting
                ? null
                : isEditMode
                    ? _updateEvent
                    : _createEvent,
          ),

          const SizedBox(height: WOrganiceSpacing.sm),

          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () => Navigator.of(context).maybePop(),
              child: const Text('Batal'),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WOrganiceSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.event_busy_outlined,
              size: 48,
              color: WOrganiceColors.muted,
            ),
            const SizedBox(height: WOrganiceSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: WOrganiceColors.muted,
                  ),
            ),
            const SizedBox(height: WOrganiceSpacing.md),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _formInitialized = false;
                  _originalEvent = null;
                  _loadEvent();
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final clientProvider = context.watch<ClientProvider>();
    final eventProvider = context.watch<EventProvider>();

    Widget content;

    if (!widget.isEditMode) {
      content = SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WOrganiceSpacing.lg,
          WOrganiceSpacing.md,
          WOrganiceSpacing.lg,
          WOrganiceSpacing.lg,
        ),
        child: _buildEventForm(
          clientProvider: clientProvider,
        ),
      );
    } else {
      content = FutureBuilder<Event?>(
        future: _eventFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: WOrganiceColors.primary,
              ),
            );
          }

          if (snapshot.hasError) {
            return _buildErrorState(
              'Gagal mengambil data acara.',
            );
          }

          final event = snapshot.data;

          if (event == null) {
            return _buildErrorState(
              eventProvider.errorMessage ??
                  'Data acara tidak ditemukan.',
            );
          }

          _initializeEditForm(event);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              WOrganiceSpacing.lg,
              WOrganiceSpacing.md,
              WOrganiceSpacing.lg,
              WOrganiceSpacing.lg,
            ),
            child: _buildEventForm(
              clientProvider: clientProvider,
              event: event,
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: WOrganiceColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            const AppHomeHeader(
              subtitle: 'RUANG ADMIN WO',
              trailing: SizedBox.shrink(),
            ),
            Expanded(child: content),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        currentIndex: widget.currentNavIndex,
        onTap: widget.onNavTap ?? (_) {},
      ),
    );
  }
}

// ============================================================
// REUSABLE FORM FIELD WRAPPER
// ============================================================

class _DetailFieldContainer extends StatelessWidget {
  final String label;
  final Widget child;

  const _DetailFieldContainer({
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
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
        child,
      ],
    );
  }
}