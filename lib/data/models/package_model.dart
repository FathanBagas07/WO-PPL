
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/wedding_package.dart';

class PackageModel extends WeddingPackage {
  const PackageModel({
    required super.packageId,
    required super.name,
    super.description,
    required super.price,
    super.services,
    super.status,
    super.createdAt,
    super.updatedAt,
  });

    factory PackageModel.fromEntity(WeddingPackage package) {
    return PackageModel(
      packageId: package.packageId,
      name: package.name,
      description: package.description,
      price: package.price,
      services: package.services,
      status: package.status,
      createdAt: package.createdAt,
      updatedAt: package.updatedAt,
    );
  }

  factory PackageModel.fromMap(
    String packageId,
    Map<String, dynamic> map,
  ) {
    final rawPrice = map['price'];

    if (rawPrice is! num) {
      throw FormatException(
        'Harga paket "$packageId" tidak valid.',
      );
    }

    final rawServices = map['services'];
    final services = <PackageService>[];

    if (rawServices != null) {
      if (rawServices is! List) {
        throw FormatException(
          'Format layanan paket "$packageId" tidak valid.',
        );
      }

      for (final item in rawServices) {
        if (item is! Map) {
          throw FormatException(
            'Data layanan paket "$packageId" tidak valid.',
          );
        }

        final serviceMap = Map<String, dynamic>.from(item);

        final serviceId = serviceMap['service_id'];
        final serviceName = serviceMap['name'];

        if (serviceId is! String ||
            serviceName is! String ||
            serviceId.isEmpty ||
            serviceName.trim().isEmpty) {
          throw FormatException(
            'ID atau nama layanan pada paket "$packageId" tidak valid.',
          );
        }

        services.add(
          PackageService(
            serviceId: serviceId,
            name: serviceName,
            description: serviceMap['description'] as String? ?? '',
          ),
        );
      }
    }

    return PackageModel(
      packageId: packageId,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: rawPrice.toInt(),
      services: services,
      status: _parseStatus(map['status']),
      createdAt: _parseDate(map['created_at']),
      updatedAt: _parseDate(map['updated_at']),
    );
  }

  factory PackageModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw FormatException(
        'Dokumen paket "${document.id}" tidak memiliki data.',
      );
    }

    return PackageModel.fromMap(document.id, data);
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'services': services
          .map(
            (service) => {
              'service_id': service.serviceId,
              'name': service.name,
              'description': service.description,
            },
          )
          .toList(),
      'status': status.name,
      if (createdAt != null)
        'created_at': Timestamp.fromDate(createdAt!),
      if (updatedAt != null)
        'updated_at': Timestamp.fromDate(updatedAt!),
    };
  }

  static PackageStatus _parseStatus(dynamic value) {
    switch (value) {
      case 'active':
        return PackageStatus.active;
      case 'inactive':
      default:
        // Status tidak dikenal dibuat nonaktif agar paket
        // tidak otomatis tampil sebagai paket aktif.
        return PackageStatus.inactive;
    }
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}
