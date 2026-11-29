import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event_model.dart';
import '../../domain/entities/event.dart';

class EventDataException implements Exception {
  final String message;

  const EventDataException(this.message);

  @override
  String toString() => message;
}

class FirebaseEventDataSource {
  final FirebaseFirestore _firestore;

  FirebaseEventDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _eventsCollection =>
      _firestore.collection('events');

  CollectionReference<Map<String, dynamic>> get _clientsCollection =>
      _firestore.collection('clients');

  /// Mengamati seluruh acara.
  Stream<List<EventModel>> watchEvents() {
    return _eventsCollection
        .orderBy('event_date')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(EventModel.fromFirestore).toList(),
        );
  }

  /// Mengamati acara milik klien tertentu.
  Stream<List<EventModel>> watchEventsByClient(String clientId) {
    return _eventsCollection
        .where('client_id', isEqualTo: clientId)
        .snapshots()
        .map((snapshot) {
          final events = snapshot.docs.map(EventModel.fromFirestore).toList();

          events.sort((a, b) => a.eventDate.compareTo(b.eventDate));

          return events;
        });
  }

  /// Mengambil detail acara berdasarkan ID.
  Future<EventModel?> getEventById(String eventId) async {
    final snapshot = await _eventsCollection.doc(eventId).get();

    if (!snapshot.exists) return null;

    return EventModel.fromFirestore(snapshot);
  }

  /// Membuat acara baru untuk klien aktif.
  ///
  /// Pemeriksaan klien dan pembuatan acara dilakukan
  /// dalam satu transaksi Firestore.
  Future<String> createEvent({
      required String clientId,
      required DateTime eventDate,
      required String startTime,
      required String endTime,
      required String location,
      required String notes,
  }) async {
    if (clientId.trim().isEmpty) {
      throw const EventDataException('Klien harus dipilih terlebih dahulu.');
    }

    if (location.trim().isEmpty) {
      throw const EventDataException('Lokasi acara tidak boleh kosong.');
    }

    final clientRef = _clientsCollection.doc(clientId);
    final eventRef = _eventsCollection.doc();

    await _firestore.runTransaction((transaction) async {
      final clientSnapshot = await transaction.get(clientRef);

      if (!clientSnapshot.exists) {
        throw const EventDataException('Klien yang dipilih tidak ditemukan.');
      }

      final clientData = clientSnapshot.data();

      if (clientData == null || clientData['status'] != 'active') {
        throw const EventDataException(
          'Acara hanya dapat dibuat untuk klien aktif.',
        );
      }

      transaction.set(eventRef, {
        'client_id': clientId,
        'event_date': Timestamp.fromDate(eventDate),
        'start_time': startTime.trim(),
        'end_time': endTime.trim(),
        'location': location.trim(),
        'notes': notes.trim(),
        'status': 'planned',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    });

    return eventRef.id;
  }

  /// Memperbarui tanggal dan lokasi acara.
  ///
  /// client_id dan status tidak diubah melalui method ini.
  Future<void> updateEvent(EventModel event) async {
    final eventRef = _eventsCollection.doc(event.eventId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(eventRef);

      if (!snapshot.exists) {
        throw const EventDataException(
          'Acara yang ingin diperbarui tidak ditemukan.',
        );
      }

      transaction.update(eventRef, {
        'event_date': Timestamp.fromDate(event.eventDate),
        'start_time': event.startTime.trim(),
        'end_time': event.endTime.trim(),
        'location': event.location.trim(),
        'notes': event.notes.trim(),
        'status': _statusToString(event.status),
        'updated_at': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Memperbarui status satu acara.
  Future<void> updateEventStatus({
    required String eventId,
    required EventStatus status,
  }) async {
    final eventRef = _eventsCollection.doc(eventId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(eventRef);

      if (!snapshot.exists) {
        throw const EventDataException(
          'Acara yang ingin diperbarui tidak ditemukan.',
        );
      }

      transaction.update(eventRef, {
        'status': _statusToString(status),
        'updated_at': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Mengubah enum EventStatus menjadi String.
  String _statusToString(EventStatus status) {
    return switch (status) {
      EventStatus.planned => 'planned',
      EventStatus.confirmed => 'confirmed',
      EventStatus.completed => 'completed',
      EventStatus.cancelled => 'cancelled',
    };
  }
}
