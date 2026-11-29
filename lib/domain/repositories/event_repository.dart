import '../entities/event.dart';

abstract class EventRepository {
  /// Mengamati seluruh acara secara real-time.
  Stream<List<Event>> watchEvents();

  /// Mengamati acara milik klien tertentu.
  Stream<List<Event>> watchEventsByClient(String clientId);

  /// Mengambil detail satu acara berdasarkan ID.
  Future<Event?> getEventById(String eventId);

  /// Membuat acara baru untuk klien tertentu.
  Future<String> createEvent({
    required String clientId,
    required DateTime eventDate,
    required String startTime,
    required String endTime,
    required String location,
    required String notes,
  });

  /// Memperbarui data acara.
  Future<void> updateEvent(Event event);

  /// Mengubah status acara.
  Future<void> updateEventStatus({
    required String eventId,
    required EventStatus status,
  });
}
