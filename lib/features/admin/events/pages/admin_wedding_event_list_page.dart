
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:worganice/features/widgets/home/app_soft_action_button.dart';

import '../../../../app/app_theme.dart';
import '../../../../domain/entities/event.dart';
import '../../../widgets/home/app_bottom_nav_bar.dart';
import '../../../widgets/home/app_home_header.dart';
import '../../../widgets/home/app_surface_card.dart';
import '../../clients/providers/client_provider.dart';
import '../providers/event_provider.dart';

typedef AppTheme = WOrganiceColors;

class AdminWeddingEventListPage extends StatefulWidget {
  const AdminWeddingEventListPage({
    super.key,
    this.currentNavIndex = 4,
    this.onNavTap,
  });

  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<AdminWeddingEventListPage> createState() =>
      _AdminWeddingEventListPageState();
}

class _AdminWeddingEventListPageState
    extends State<AdminWeddingEventListPage> {
  final TextEditingController _searchController =
      TextEditingController();

  String _selectedStatus = 'all';
  String _searchQuery = '';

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<EventProvider>().loadEvents();
    });

    _searchController.addListener(_handleSearch);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleSearch)
      ..dispose();

    super.dispose();
  }

  void _handleSearch() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  List<Event> _filterEvents(
    List<Event> events,
    ClientProvider clientProvider,
  ) {
    return events.where((event) {
      final client = _findClient(
        event.clientId,
        clientProvider,
      );

      final clientName = client?.namaPasangan.toLowerCase() ?? '';
      final location = event.location.toLowerCase();
      final notes = event.notes.toLowerCase();
      final status = event.status.name.toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          clientName.contains(_searchQuery) ||
          location.contains(_searchQuery) ||
          notes.contains(_searchQuery);

      final matchesStatus = _selectedStatus == 'all' ||
          status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  dynamic _findClient(
    String clientId,
    ClientProvider provider,
  ) {
    for (final client in provider.clients) {
      if (client.clientId == clientId) {
        return client;
      }
    }

    return null;
  }

  String _formatDate(DateTime date) {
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

  String _formatStatus(EventStatus status) {
    switch (status) {
      case EventStatus.planned:
        return 'Direncanakan';

      case EventStatus.confirmed:
        return 'Dikonfirmasi';

      case EventStatus.completed:
        return 'Selesai';

      case EventStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  Color _statusColor(EventStatus status) {
    switch (status) {
      case EventStatus.planned:
        return AppTheme.primary;

      case EventStatus.confirmed:
        return AppTheme.sage;

      case EventStatus.completed:
        return AppTheme.muted;

      case EventStatus.cancelled:
        return AppTheme.error;
    }
  }

  void _handleNavTap(int index) {
    widget.onNavTap?.call(index);
  }

  void _openEventOverview(Event event) {
    context.push('/admin/events/${event.eventId}');
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final clientProvider = context.watch<ClientProvider>();

    final events = _filterEvents(
      eventProvider.events,
      clientProvider,
    );

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppHomeHeader(
              subtitle: 'Kelola jadwal acara pernikahan',
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await eventProvider.loadEvents();
                  await clientProvider.loadClients();
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    24,
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Jadwal Acara',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            context.push('/admin/events/new');
                          },
                          icon: const Icon(Icons.add_circle),
                          color: AppTheme.primary,
                          tooltip: 'Tambah acara',
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari klien, lokasi, atau catatan...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppTheme.line,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppTheme.line,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    _buildStatusFilter(),

                    const SizedBox(height: 20),

                    if (eventProvider.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (eventProvider.errorMessage != null)
                      _buildErrorState(
                        eventProvider.errorMessage!,
                      )
                    else if (events.isEmpty)
                      _buildEmptyState()
                    else ...[
                      Text(
                        '${events.length} acara ditemukan',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color: AppTheme.muted,
                              fontWeight: FontWeight.w600,
                            ),
                      ),

                      const SizedBox(height: 12),

                      ...events.map(
                        (event) => _buildEventCard(
                          event,
                          clientProvider,
                        ),
                      ),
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
        currentIndex: widget.currentNavIndex,
        onTap: _handleNavTap,
      ),
    );
  }

  Widget _buildStatusFilter() {
    final filters = [
      ('all', 'Semua'),
      ('planned', 'Direncanakan'),
      ('confirmed', 'Dikonfirmasi'),
      ('completed', 'Selesai'),
      ('cancelled', 'Dibatalkan'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedStatus == filter.$1;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter.$2),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _selectedStatus = filter.$1;
                });
              },
              selectedColor: AppTheme.pale,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppTheme.primary
                    : AppTheme.muted,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppTheme.primary
                    : AppTheme.line,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEventCard(
    Event event,
    ClientProvider clientProvider,
  ) {
    final client = _findClient(
      event.clientId,
      clientProvider,
    );

    final clientName = client?.namaPasangan ?? 'Klien tidak ditemukan';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppSurfaceCard(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        child: InkWell(
          onTap: () => _openEventOverview(event),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      clientName,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            color: AppTheme.ink,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(event.status),
                ],
              ),

              const SizedBox(height: 14),

              _buildInfoRow(
                Icons.calendar_month_outlined,
                _formatDate(event.eventDate),
              ),

              const SizedBox(height: 8),

              _buildInfoRow(
                Icons.access_time,
                '${event.startTime} - ${event.endTime}',
              ),

              const SizedBox(height: 8),

              _buildInfoRow(
                Icons.location_on_outlined,
                event.location,
              ),

              if (event.notes.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildInfoRow(
                  Icons.notes_outlined,
                  event.notes,
                ),
              ],

              const SizedBox(height: 14),

              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Lihat detail',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(EventStatus status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _formatStatus(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String text,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: AppTheme.muted,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(
                  color: AppTheme.muted,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return AppSurfaceCard(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_outlined,
            size: 48,
            color: AppTheme.muted,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada acara',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Acara pernikahan yang dibuat akan ditampilkan di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.muted,
            ),
          ),
          const SizedBox(height: 16),
          AppSoftActionButton(
            label: 'Tambah Acara',
            onPressed: () {
              context.push('/admin/events/new');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return AppSurfaceCard(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            size: 40,
            color: AppTheme.error,
          ),
          const SizedBox(height: 12),
          Text(
            'Gagal memuat acara',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.muted,
            ),
          ),
          const SizedBox(height: 16),
          AppSoftActionButton(
            label: 'Coba Lagi',
            onPressed: () {
              context.read<EventProvider>().loadEvents();
            },
          ),
        ],
      ),
    );
  }
}
