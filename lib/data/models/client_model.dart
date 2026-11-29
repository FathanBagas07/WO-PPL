
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/client.dart';

class ClientModel extends Client {
  const ClientModel({
    required super.clientId,
    super.userId,
    required super.namaPasangan1,
    required super.namaPasangan2,
    required super.email,
    required super.kontak,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ClientModel.fromEntity(Client client) {
    return ClientModel(
      clientId: client.clientId,
      userId: client.userId,
      namaPasangan1: client.namaPasangan1,
      namaPasangan2: client.namaPasangan2,
      email: client.email,
      kontak: client.kontak,
      status: client.status,
      createdAt: client.createdAt,
      updatedAt: client.updatedAt,
    );
  }

  factory ClientModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    if (!snapshot.exists) {
      throw FormatException(
        'Dokumen klien ${snapshot.id} tidak ditemukan.',
      );
    }

    final data = snapshot.data();

    if (data == null) {
      throw FormatException(
        'Data klien ${snapshot.id} tidak tersedia.',
      );
    }

    return ClientModel(
      clientId: snapshot.id,
      userId: _readOptionalString(data, 'user_id'),
      namaPasangan1: _readRequiredString(data, 'nama_pasangan_1'),
      namaPasangan2: _readRequiredString(data, 'nama_pasangan_2'),
      email: _readRequiredString(data, 'email'),
      kontak: _readRequiredString(data, 'kontak'),
      status: _parseStatus(data['status']),
      createdAt: _parseTimestamp(data['created_at'], 'created_at'),
      updatedAt: _parseTimestamp(data['updated_at'], 'updated_at'),
    );
  }

  static String _readRequiredString(
    Map<String, dynamic> data,
    String field,
  ) {
    final value = data[field];

    if (value is! String || value.trim().isEmpty) {
      throw FormatException(
        'Field $field tidak valid atau kosong.',
      );
    }

    return value.trim();
  }

  static String? _readOptionalString(
    Map<String, dynamic> data,
    String field,
  ) {
    final value = data[field];

    if (value == null) return null;

    if (value is! String) {
      throw FormatException('Field $field harus berupa teks.');
    }

    return value.trim().isEmpty ? null : value.trim();
  }

  static DateTime _parseTimestamp(
    dynamic value,
    String field,
  ) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    throw FormatException('Field $field bukan Timestamp yang valid.');
  }

  static ClientStatus _parseStatus(dynamic value) {
    return switch (value) {
      'active' => ClientStatus.active,
      'inactive' => ClientStatus.inactive,
      _ => throw const FormatException(
          'Status klien tidak valid.',
        ),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'user_id': userId,
      'nama_pasangan_1': namaPasangan1,
      'nama_pasangan_2': namaPasangan2,
      'email': email,
      'kontak': kontak,
      'status': status == ClientStatus.active ? 'active' : 'inactive',
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }
}