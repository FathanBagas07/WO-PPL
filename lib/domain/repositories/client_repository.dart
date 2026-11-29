
import '../entities/client.dart';

abstract class ClientRepository {
  Stream<List<Client>> watchClients();

  Future<Client?> getClientById(String clientId);

  Future<String> createClient({
    required String namaPasangan1,
    required String namaPasangan2,
    required String email,
    required String kontak,
  });

  Future<void> updateClient(Client client);

  Future<void> deactivateClient(String clientId);
}
