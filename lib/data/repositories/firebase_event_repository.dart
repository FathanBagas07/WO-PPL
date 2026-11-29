import 'package:firebase_core/firebase_core.dart';

import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../datasources/firebase_event_datasource.dart';
import '../models/event_model.dart';

class EventRepositoryException implements Exception {
  final String message;

  const EventRepositoryException(this.message);

  @override
  String toString() => message;
}

class FirebaseEventRepository implements EventRepository {
  final FirebaseEventDataSource _dataSource;

  FirebaseEventRepository({
    required FirebaseEventDataSource dataSource,
  // ignore: prefer_initializing_formals
  }) : _dataSource = dataSource;

  @override
  Stream<List<Event>> watchEvents() {
    return _watchStream(_dataSource.watchEvents());
  }

  @override
  Stream<List<Event>> watchEventsByClient(String clientId) {
    return _watchStream(_dataSource.watchEventsByClient(clientId));
  }

  @override
  Future<Event?> getEventById(String eventId) async {
    try {
      return await _dataSource.getEventById(eventId);
    } catch (error) {
      throw _mapException(error);
    }
  }

 @override
Future<String> createEvent({
  required String clientId,
  required DateTime eventDate,
  required String startTime,
  required String endTime,
  required String location,
  required String notes,
}) async {
  try {
    return await _dataSource.createEvent(
      clientId: clientId,
      eventDate: eventDate,
      startTime: startTime,
      endTime: endTime,
      location: location,
      notes: notes,
    );
  } on EventDataException catch (error) {
    throw EventRepositoryException(error.message);
  } on FirebaseException catch (error) {
    throw EventRepositoryException(
      'Gagal menyimpan acara: ${error.message ?? error.code}',
    );
  } catch (_) {
    throw const EventRepositoryException(
      'Terjadi kesalahan saat menambahkan acara.',
    );
  }
}

  @override
  Future<void> updateEvent(Event event) async {
    try {
      await _dataSource.updateEvent(EventModel.fromEntity(event));
    } catch (error) {
      throw _mapException(error);
    }
  }

  @override
  Future<void> updateEventStatus({
    required String eventId,
    required EventStatus status,
  }) async {
    try {
      await _dataSource.updateEventStatus(eventId: eventId, status: status);
    } catch (error) {
      throw _mapException(error);
    }
  }

  Stream<List<Event>> _watchStream(Stream<List<Event>> source) async* {
    try {
      await for (final events in source) {
        yield events;
      }
    } catch (error) {
      throw _mapException(error);
    }
  }

  EventRepositoryException _mapException(Object error) {
    if (error is EventRepositoryException) {
      return error;
    }

    if (error is EventDataException) {
      return EventRepositoryException(error.message);
    }

    if (error is FirebaseException) {
      return EventRepositoryException(_firebaseErrorMessage(error));
    }

    if (error is FormatException) {
      return const EventRepositoryException('Format data acara tidak valid.');
    }

    return const EventRepositoryException(
      'Terjadi kesalahan saat mengelola data acara.',
    );
  }

  String _firebaseErrorMessage(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return 'Anda tidak memiliki izin untuk mengakses data acara.';
      case 'unavailable':
        return 'Layanan sedang tidak tersedia. Periksa koneksi internet Anda.';
      case 'not-found':
        return 'Data acara tidak ditemukan.';
      case 'deadline-exceeded':
        return 'Permintaan membutuhkan waktu terlalu lama.';
      default:
        return 'Terjadi kesalahan saat menghubungkan ke database.';
    }
  }
}
