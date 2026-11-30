
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../domain/entities/wedding_package.dart';
import '../../../../domain/repositories/package_repository.dart';

class PackageProvider extends ChangeNotifier {
  final PackageRepository _repository;

  PackageProvider({
    required this._repository,
  });

  List<WeddingPackage> _packages = [];

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  StreamSubscription<List<WeddingPackage>>? _packagesSubscription;

  List<WeddingPackage> get packages => List.unmodifiable(_packages);

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  List<WeddingPackage> get activePackages {
    return _packages
        .where((package) => package.isActive)
        .toList();
  }

  List<WeddingPackage> get inactivePackages {
    return _packages
        .where((package) => package.isInactive)
        .toList();
  }

  WeddingPackage? getPackageById(String packageId) {
    try {
      return _packages.firstWhere(
        (package) => package.packageId == packageId,
      );
    } catch (_) {
      return null;
    }
  }

  /// Memulai pemantauan katalog paket secara real-time.
  Future<void> loadPackages() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await _packagesSubscription?.cancel();

    _packagesSubscription = _repository.watchPackages().listen(
      (packages) {
        _packages = packages;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = _mapError(error);
        notifyListeners();
      },
    );
  }

  /// Mengambil detail paket dari repository.
  Future<WeddingPackage?> getPackage(String packageId) async {
    try {
      _errorMessage = null;
      return await _repository.getPackage(packageId);
    } catch (error) {
      _errorMessage = _mapError(error);
      notifyListeners();
      rethrow;
    }
  }

  /// Menambahkan paket baru.
  Future<String> createPackage(WeddingPackage package) async {
    _setSaving(true);

    try {
      _validatePackage(package);

      final packageId = await _repository.createPackage(package);

      _errorMessage = null;
      return packageId;
    } catch (error) {
      _errorMessage = _mapError(error);
      rethrow;
    } finally {
      _setSaving(false);
    }
  }

  /// Memperbarui informasi paket.
  Future<void> updatePackage(WeddingPackage package) async {
    _setSaving(true);

    try {
      _validatePackage(package);

      await _repository.updatePackage(package);

      _errorMessage = null;
    } catch (error) {
      _errorMessage = _mapError(error);
      rethrow;
    } finally {
      _setSaving(false);
    }
  }

  /// Mengaktifkan atau menonaktifkan paket.
  Future<void> updatePackageStatus(
    String packageId,
    PackageStatus status,
  ) async {
    _setSaving(true);

    try {
      await _repository.updatePackageStatus(packageId, status);

      _errorMessage = null;
    } catch (error) {
      _errorMessage = _mapError(error);
      rethrow;
    } finally {
      _setSaving(false);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _validatePackage(WeddingPackage package) {
    if (package.name.trim().isEmpty) {
      throw ArgumentError('Nama paket wajib diisi.');
    }

    if (package.price < 0) {
      throw ArgumentError('Harga paket tidak boleh negatif.');
    }

    for (final service in package.services) {
      if (service.name.trim().isEmpty) {
        throw ArgumentError('Nama layanan wajib diisi.');
      }

      if (service.serviceId.trim().isEmpty) {
        throw ArgumentError('ID layanan tidak boleh kosong.');
      }
    }
  }

  void _setSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  
  String _mapError(Object error) {
    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Data paket tidak valid.';
    }
  
    if (error is FirebaseException) {
      debugPrint('''
  ========== PACKAGE FIREBASE ERROR ==========
  Code    : ${error.code}
  Message : ${error.message}
  Plugin  : ${error.plugin}
  =============================================
  ''');
  
      switch (error.code) {
        case 'permission-denied':
          return 'Akses ditolak oleh Firestore. Periksa akun Admin dan Security Rules.';
  
        case 'unauthenticated':
          return 'Sesi login tidak valid. Silakan login kembali.';
  
        case 'unavailable':
          return 'Layanan Firebase sedang tidak tersedia. Periksa koneksi internet.';
  
        case 'failed-precondition':
          return 'Operasi tidak dapat dilakukan karena prasyarat Firestore belum terpenuhi.';
  
        case 'invalid-argument':
          return 'Format data paket tidak sesuai dengan ketentuan Firestore.';
  
        default:
          return 'Gagal mengelola paket (${error.code}). ${error.message ?? ''}';
      }
    }
  
    debugPrint('PACKAGE UNKNOWN ERROR: $error');
  
    return 'Terjadi kesalahan saat mengelola paket: $error';
  }

  @override
  void dispose() {
    _packagesSubscription?.cancel();
    super.dispose();
  }
}
