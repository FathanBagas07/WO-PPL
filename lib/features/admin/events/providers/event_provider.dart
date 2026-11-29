
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:worganice/data/repositories/firebase_event_repository.dart';

import '../../../../domain/entities/event.dart';
import '../../../../domain/repositories/event_repository.dart';

class EventProvider extends ChangeNotifier {
  final EventRepository _repository;

  EventProvider({required this._repository});

  StreamSubscription<List<Event>>? _eventsSubscription;

  List<Event> _events = [];

  bool _isLoading = false;
  bool _isSaving = false;

  String? _errorMessage;
  String? _successMessage;

  String _searchQuery = '';
  EventStatus? _statusFilter;

  // GETTERS

  List<Event> get events => List.unmodifiable(_events);

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  String? get successMessage => _successMessage;

  String get searchQuery => _searchQuery;

  EventStatus? get statusFilter => _statusFilter;

  // FILTERED EVENTS

  List<Event> get filteredEvents {
    final query = _searchQuery.toLowerCase().trim();

    final result = _events.where((event) {
      final matchesSearch =
          query.isEmpty ||
          event.location.toLowerCase().contains(query) ||
          event.clientId.toLowerCase().contains(query) ||
          event.eventId.toLowerCase().contains(query) ||
          event.notes.toLowerCase().contains(query);

      final matchesStatus =
          _statusFilter == null || event.status == _statusFilter;

      return matchesSearch && matchesStatus;
    }).toList();

    result.sort((a, b) => a.eventDate.compareTo(b.eventDate));

    return result;
  }

  // LOAD EVENTS

  Future<void> loadEvents() async {
    await _subscribeToEvents(_repository.watchEvents());
  }

  Future<void> loadEventsByClient(String clientId) async {
    await _subscribeToEvents(
      _repository.watchEventsByClient(clientId),
    );
  }

  Future<void> _subscribeToEvents(
    Stream<List<Event>> stream,
  ) async {
    await _eventsSubscription?.cancel();

    _events = [];
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;

    notifyListeners();

    _eventsSubscription = stream.listen(
      (events) {
        _events = events;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = _readErrorMessage(error);
        notifyListeners();
      },
    );
  }

  // SEARCH & FILTER

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(EventStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    notifyListeners();
  }

  // CREATE EVENT

  Future<bool> createEvent({
    required String clientId,
    required DateTime eventDate,
    required String startTime,
    required String endTime,
    required String location,
    String notes = '',
  }) async {
    final validationError = _validateEventFields(
      startTime: startTime,
      endTime: endTime,
      location: location,
    );

    if (validationError != null) {
      _setError(validationError);
      return false;
    }

    _setSaving(true);

    try {
      await _repository.createEvent(
        clientId: clientId,
        eventDate: eventDate,
        startTime: startTime.trim(),
        endTime: endTime.trim(),
        location: location.trim(),
        notes: notes.trim(),
      );

      _successMessage = 'Acara berhasil ditambahkan.';
      _errorMessage = null;

      return true;
    } catch (error) {
      _errorMessage = _readErrorMessage(error);
      _successMessage = null;
      return false;
    } finally {
      _setSaving(false);
    }
  }

  // UPDATE EVENT

  Future<bool> updateEvent(Event event) async {
    final validationError = _validateEventFields(
      startTime: event.startTime,
      endTime: event.endTime,
      location: event.location,
    );

    if (validationError != null) {
      _setError(validationError);
      return false;
    }

    _setSaving(true);

    try {
      await _repository.updateEvent(event);

      _successMessage = 'Perubahan acara berhasil disimpan.';
      _errorMessage = null;

      return true;
    } catch (error) {
      _errorMessage = _readErrorMessage(error);
      _successMessage = null;
      return false;
    } finally {
      _setSaving(false);
    }
  }

  // UPDATE EVENT STATUS

  Future<bool> updateEventStatus({
    required String eventId,
    required EventStatus status,
  }) async {
    _setSaving(true);

    try {
      await _repository.updateEventStatus(
        eventId: eventId,
        status: status,
      );

      _successMessage = 'Status acara berhasil diperbarui.';
      _errorMessage = null;

      return true;
    } catch (error) {
      _errorMessage = _readErrorMessage(error);
      _successMessage = null;
      return false;
    } finally {
      _setSaving(false);
    }
  }

  // GET EVENT DETAIL

  Future<Event?> getEventById(String eventId) async {
    _errorMessage = null;

    try {
      return await _repository.getEventById(eventId);
    } catch (error) {
      _errorMessage = _readErrorMessage(error);
      notifyListeners();
      return null;
    }
  }

  // VALIDATION

  String? _validateEventFields({
    required String startTime,
    required String endTime,
    required String location,
  }) {
    if (location.trim().isEmpty) {
      return 'Lokasi acara wajib diisi.';
    }

    final startMinutes = _parseTimeToMinutes(startTime);
    final endMinutes = _parseTimeToMinutes(endTime);

    if (startMinutes == null || endMinutes == null) {
      return 'Format jam harus menggunakan HH:mm.';
    }

    if (endMinutes <= startMinutes) {
      return 'Jam selesai harus lebih akhir daripada jam mulai.';
    }

    return null;
  }

  int? _parseTimeToMinutes(String value) {
    final time = value.trim();

    final match = RegExp(
      r'^([01]\d|2[0-3]):([0-5]\d)$',
    ).firstMatch(time);

    if (match == null) return null;

    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);

    return hour * 60 + minute;
  }

  // MESSAGE HANDLING

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  void _setSaving(bool value) {
    _isSaving = value;

    if (value) {
      _errorMessage = null;
      _successMessage = null;
    }

    notifyListeners();
  }

  String _readErrorMessage(Object error) {
    if (error is EventRepositoryException) {
      return error.message;
    }

    return 'Terjadi kesalahan saat mengelola acara.';
  }

  // DISPOSE

  @override
  void dispose() {
    _eventsSubscription?.cancel();
    super.dispose();
  }
}