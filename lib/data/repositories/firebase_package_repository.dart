
import '../../domain/entities/wedding_package.dart';
import '../../domain/repositories/package_repository.dart';
import '../datasources/firebase_package_datasource.dart';
import '../models/package_model.dart';

class FirebasePackageRepository implements PackageRepository {
  final FirebasePackageDataSource _dataSource;

  FirebasePackageRepository({
    required this._dataSource,
  });

  @override
  Stream<List<WeddingPackage>> watchPackages() {
    return _dataSource.watchPackages().map(
      (packages) => packages
          .map<WeddingPackage>((package) => package)
          .toList(),
    );
  }

  @override
  Future<WeddingPackage?> getPackage(String packageId) async {
    return _dataSource.getPackage(packageId);
  }

  @override
  Future<String> createPackage(WeddingPackage package) {
    final model = PackageModel.fromEntity(package);
    return _dataSource.createPackage(model);
  }

  @override
  Future<void> updatePackage(WeddingPackage package) {
    final model = PackageModel.fromEntity(package);
    return _dataSource.updatePackage(model);
  }

  @override
  Future<void> updatePackageStatus(
    String packageId,
    PackageStatus status,
  ) {
    return _dataSource.updatePackageStatus(packageId, status);
  }
}
