import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/event.dart';

class EventModel extends Event {
  const EventModel({
    required super.eventId,
    required super.clientId,
    required super.eventDate,
    required super.startTime,
    required super.endTime,
    required super.location,
    required super.status,
    required super.notes,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Mengubah Event Entity menjadi EventModel.
  factory EventModel.fromEntity(Event event) {
    return EventModel(
      eventId: event.eventId,
      clientId: event.clientId,
      eventDate: event.eventDate,
      startTime: event.startTime,
      endTime: event.endTime,
      location: event.location,
      status: event.status,
      notes: event.notes,
      createdAt: event.createdAt,
      updatedAt: event.updatedAt,
    );
  }

  /// Mengubah dokumen Firestore menjadi EventModel.
  factory EventModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    if (!snapshot.exists) {
      throw FormatException('Dokumen acara ${snapshot.id} tidak ditemukan.');
    }

    final data = snapshot.data();

    if (data == null) {
      throw FormatException('Data acara ${snapshot.id} tidak tersedia.');
    }

    return EventModel(
      eventId: snapshot.id,
      clientId: _readRequiredString(data, 'client_id'),
      eventDate: _parseTimestamp(data['event_date'], 'event_date'),
      startTime: _readRequiredString(data, 'start_time'),
      endTime: _readRequiredString(data, 'end_time'),
      location: _readRequiredString(data, 'location'),
      status: _parseStatus(data['status']),
      notes: _readOptionalString(data, 'notes'),
      createdAt: _parseTimestamp(data['created_at'], 'created_at'),
      updatedAt: _parseTimestamp(data['updated_at'], 'updated_at'),
    );
  }

  /// Membaca field String yang wajib tersedia.
  static String _readRequiredString(Map<String, dynamic> data, String field) {
    final value = data[field];

    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Field $field tidak valid atau kosong.');
    }

    return value.trim();
  }

  /// Mengubah Firestore Timestamp menjadi DateTime.
  static DateTime _parseTimestamp(dynamic value, String field) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    throw FormatException('Field $field bukan Timestamp yang valid.');
  }

  /// Mengubah String status menjadi EventStatus.
  static EventStatus _parseStatus(dynamic value) {
    return switch (value) {
      'planned' => EventStatus.planned,
      'confirmed' => EventStatus.confirmed,
      'completed' => EventStatus.completed,
      'cancelled' => EventStatus.cancelled,
      _ => throw const FormatException('Status acara tidak valid.'),
    };
  }

  /// Mengubah EventModel menjadi Map Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'client_id': clientId,
      'event_date': Timestamp.fromDate(eventDate),
      'location': location,
      'status': _statusToString(status),
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  static String _statusToString(EventStatus status) {
    return switch (status) {
      EventStatus.planned => 'planned',
      EventStatus.confirmed => 'confirmed',
      EventStatus.completed => 'completed',
      EventStatus.cancelled => 'cancelled',
    };
  }

  static String _readOptionalString(
    Map<String, dynamic> data,
    String field,
  ) {
    final value = data[field];
  
    if (value == null) {
      return '';
    }
  
    if (value is String) {
      return value;
    }
  
    throw FormatException(
      'Field "$field" harus berupa String.',
    );
  }
  }
  