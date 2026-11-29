import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../datasources/firebase_client_data_source.dart';
import '../models/client_model.dart';

class ClientRepositoryException implements Exception {
  final String message;

  const ClientRepositoryException(this.message);

  @override
  String toString() => message;
}

class FirebaseClientRepository implements ClientRepository {
  final FirebaseClientDataSource _dataSource;

  FirebaseClientRepository({FirebaseClientDataSource? dataSource})
    : _dataSource = dataSource ?? FirebaseClientDataSource();

  @override
  Stream<List<Client>> watchClients() {
    return _dataSource
        .watchClients()
        .map<List<Client>>((clients) => clients)
        .handleError((error) {
          throw _mapException(error);
        });
  }

  @override
  Future<Client?> getClientById(String clientId) async {
    try {
      return await _dataSource.getClientById(clientId);
    } catch (error) {
      throw _mapException(error);
    }
  }

  
  @override
  Future<String> createClient({
    required String namaPasangan1,
    required String namaPasangan2,
    required String email,
    required String kontak,
  }) async {
    try {
      return await _dataSource.createClient(
        namaPasangan1: namaPasangan1,
        namaPasangan2: namaPasangan2,
        email: email,
        kontak: kontak,
      );
    } catch (error) {
      throw _mapException(error);
    }
  }

  @override
  Future<void> updateClient(Client client) async {
    try {
      final clientModel = ClientModel.fromEntity(client);
      await _dataSource.updateClient(clientModel);
    } catch (error) {
      throw _mapException(error);
    }
  }

  @override
  Future<void> deactivateClient(String clientId) async {
    try {
      await _dataSource.deactivateClient(clientId);
    } catch (error) {
      throw _mapException(error);
    }
  }

  ClientRepositoryException _mapException(Object error) {
    if (error is ClientRepositoryException) {
      return error;
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return const ClientRepositoryException(
            'Anda tidak memiliki izin untuk mengakses data klien.',
          );

        case 'unavailable':
          return const ClientRepositoryException(
            'Layanan sedang tidak tersedia. Periksa koneksi internet Anda.',
          );

        case 'not-found':
          return const ClientRepositoryException('Data klien tidak ditemukan.');

        case 'already-exists':
          return const ClientRepositoryException('Data klien sudah tersedia.');

        default:
          return ClientRepositoryException(
            'Terjadi kesalahan saat mengakses data klien: ${error.message ?? error.code}',
          );
      }
    }

    if (error is FormatException) {
      return ClientRepositoryException(
        'Format data klien tidak valid: ${error.message}',
      );
    }

    return const ClientRepositoryException(
      'Terjadi kesalahan saat memproses data klien. Silakan coba kembali.',
    );
  }
}
