
enum ClientStatus {
  active,
  inactive,
}

class Client {
  final String clientId;
  final String? userId;
  final String namaPasangan1;
  final String namaPasangan2;
  final String email;
  final String kontak;
  final ClientStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Client({
    required this.clientId,
    this.userId,
    required this.namaPasangan1,
    required this.namaPasangan2,
    required this.email,
    required this.kontak,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  String get namaPasangan => '$namaPasangan1 & $namaPasangan2';

  bool get isActive => status == ClientStatus.active;

  bool get isInactive => status == ClientStatus.inactive;
}
