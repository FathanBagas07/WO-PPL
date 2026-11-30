
enum PackageStatus {
  active,
  inactive,
}

class PackageService {
  final String serviceId;
  final String name;
  final String description;

  const PackageService({
    required this.serviceId,
    required this.name,
    this.description = '',
  });

  PackageService copyWith({
    String? serviceId,
    String? name,
    String? description,
  }) {
    return PackageService(
      serviceId: serviceId ?? this.serviceId,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }
}

class WeddingPackage {
  final String packageId;
  final String name;
  final String description;
  final int price;
  final List<PackageService> services;
  final PackageStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const WeddingPackage({
    required this.packageId,
    required this.name,
    this.description = '',
    required this.price,
    this.services = const [],
    this.status = PackageStatus.active,
    this.createdAt,
    this.updatedAt,
  });

  bool get isActive => status == PackageStatus.active;

  bool get isInactive => status == PackageStatus.inactive;

  WeddingPackage copyWith({
    String? packageId,
    String? name,
    String? description,
    int? price,
    List<PackageService>? services,
    PackageStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WeddingPackage(
      packageId: packageId ?? this.packageId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      services: services ?? this.services,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
