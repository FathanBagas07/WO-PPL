
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/client_model.dart';

class FirebaseClientDataSource {
  final FirebaseFirestore _firestore;

  FirebaseClientDataSource({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _clientsCollection =>
      _firestore.collection('clients');

  Stream<List<ClientModel>> watchClients() {
    return _clientsCollection
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(ClientModel.fromFirestore)
              .toList(),
        );
  }

  Future<ClientModel?> getClientById(String clientId) async {
    final snapshot = await _clientsCollection.doc(clientId).get();

    if (!snapshot.exists) return null;

    return ClientModel.fromFirestore(snapshot);
  }

  Future<String> createClient({
    required String namaPasangan1,
    required String namaPasangan2,
    required String email,
    required String kontak,
  }) async {
    final document = await _clientsCollection.add({
      'user_id': null,
      'nama_pasangan_1': namaPasangan1.trim(),
      'nama_pasangan_2': namaPasangan2.trim(),
      'email': email.trim().toLowerCase(),
      'kontak': kontak.trim(),
      'status': 'active',
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  Future<void> updateClient(ClientModel client) async {
    await _clientsCollection.doc(client.clientId).update({
      'nama_pasangan_1': client.namaPasangan1.trim(),
      'nama_pasangan_2': client.namaPasangan2.trim(),
      'email': client.email.trim().toLowerCase(),
      'kontak': client.kontak.trim(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deactivateClient(String clientId) async {
    await _clientsCollection.doc(clientId).update({
      'status': 'inactive',
      'updated_at': FieldValue.serverTimestamp(),
    });
  }
}
