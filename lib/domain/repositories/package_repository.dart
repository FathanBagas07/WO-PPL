import '../entities/wedding_package.dart';

abstract class PackageRepository {
  /// Mengamati seluruh katalog paket, termasuk paket nonaktif.
  Stream<List<WeddingPackage>> watchPackages();

  /// Mengambil detail paket berdasarkan ID.
  Future<WeddingPackage?> getPackage(String packageId);

  /// Menambahkan paket baru.
  /// Mengembalikan ID dokumen yang dibuat di Firestore.
  Future<String> createPackage(WeddingPackage package);

  /// Memperbarui informasi paket.
  Future<void> updatePackage(WeddingPackage package);

  /// Mengubah status aktif/nonaktif paket.
  Future<void> updatePackageStatus(
    String packageId,
    PackageStatus status,
  );
}