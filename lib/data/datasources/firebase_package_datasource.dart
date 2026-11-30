
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:worganice/domain/entities/wedding_package.dart';
import 'package:flutter/foundation.dart';

import '../models/package_model.dart';

class FirebasePackageDataSource {
  final FirebaseFirestore _firestore;

  FirebasePackageDataSource({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _packagesCollection {
    return _firestore.collection('packages');
  }

  /// Mengamati seluruh katalog paket.
  ///
  /// Paket aktif dan nonaktif tetap dikembalikan.
  /// Pengaturan visibilitas dilakukan pada lapisan presentation.
  Stream<List<PackageModel>> watchPackages() {
    return _packagesCollection
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return PackageModel.fromFirestore(document);
      }).toList();
    });
  }

  /// Mengambil satu paket berdasarkan ID.
  Future<PackageModel?> getPackage(String packageId) async {
    final document = await _packagesCollection.doc(packageId).get();

    if (!document.exists) {
      return null;
    }

    return PackageModel.fromFirestore(document);
  }

    /// Membuat dokumen paket baru dengan ID otomatis.
    Future<String> createPackage(PackageModel package) async {
    _validatePackage(package);

    final document = _packagesCollection.doc();

    final data = package.toMap()
      ..['created_at'] = FieldValue.serverTimestamp()
      ..['updated_at'] = FieldValue.serverTimestamp();

    debugPrint('PACKAGE CREATE DATA: $data');

    try {
      await document.set(data);
      debugPrint('PACKAGE CREATED: ${document.id}');
      return document.id;
    } on FirebaseException catch (error) {
      debugPrint('PACKAGE CREATE FAILED: ${error.code}');
      debugPrint('PACKAGE CREATE MESSAGE: ${error.message}');
      rethrow;
    }
  }

  /// Memperbarui informasi paket.
  ///
  /// created_at tidak diubah ketika paket diedit.
  Future<void> updatePackage(PackageModel package) async {
    _validatePackage(package);

    if (package.packageId.trim().isEmpty) {
      throw ArgumentError('ID paket tidak boleh kosong.');
    }

    final data = package.toMap()
      ..remove('created_at')
      ..['updated_at'] = FieldValue.serverTimestamp();

    await _packagesCollection
        .doc(package.packageId)
        .update(data);
  }

  /// Mengubah status aktif/nonaktif paket.
  Future<void> updatePackageStatus(
    String packageId,
    PackageStatus status,
  ) async {
    if (packageId.trim().isEmpty) {
      throw ArgumentError('ID paket tidak boleh kosong.');
    }

    await _packagesCollection.doc(packageId).update({
      'status': status.name,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  /// Validasi dasar sebelum data dikirim ke Firestore.
  void _validatePackage(PackageModel package) {
    if (package.name.trim().isEmpty) {
      throw ArgumentError('Nama paket wajib diisi.');
    }

    if (package.price < 0) {
      throw ArgumentError('Harga paket tidak boleh negatif.');
    }

    for (final service in package.services) {
      if (service.serviceId.trim().isEmpty) {
        throw ArgumentError('ID layanan tidak boleh kosong.');
      }

      if (service.name.trim().isEmpty) {
        throw ArgumentError('Nama layanan wajib diisi.');
      }
    }
  }
}