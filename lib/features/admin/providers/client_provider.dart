
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../domain/entities/client.dart';
import '../../../../domain/repositories/client_repository.dart';

enum ClientFilter {
  all,
  active,
  inactive,
}

class ClientProvider extends ChangeNotifier {
  final ClientRepository _repository;
  
  ClientProvider({
    required this._repository,
  }) {
    loadClients();
  }

  StreamSubscription<List<Client>>? _clientsSubscription;

  List<Client> _clients = [];

  bool _isLoading = true;
  bool _isSaving = false;

  String? _errorMessage;

  String _searchQuery = '';

  ClientFilter _filter = ClientFilter.all;

  List<Client> get clients => List.unmodifiable(_clients);

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;

  ClientFilter get filter => _filter;

  bool get hasClients => _clients.isNotEmpty;

  /// Daftar klien setelah pencarian dan filter diterapkan.
  List<Client> get filteredClients {
    final query = _searchQuery.trim().toLowerCase();

    return _clients.where((client) {
      final matchesSearch =
          client.namaPasangan.toLowerCase().contains(query) ||
          client.kontak.toLowerCase().contains(query);

      final matchesFilter = switch (_filter) {
        ClientFilter.all => true,
        ClientFilter.active => client.status == ClientStatus.active,
        ClientFilter.inactive => client.status == ClientStatus.inactive,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get activeClientCount {
    return _clients
        .where((client) => client.status == ClientStatus.active)
        .length;
  }

  int get inactiveClientCount {
    return _clients
        .where((client) => client.status == ClientStatus.inactive)
        .length;
  }

  /// Mengambil dan mengamati perubahan data klien.
  Future<void> loadClients() async {
    await _clientsSubscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _clientsSubscription = _repository.watchClients().listen(
      (clients) {
        _clients = clients;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _errorMessage = _getErrorMessage(error);
        notifyListeners();
      },
    );
  }

  /// Mengatur kata kunci pencarian.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Mengatur filter status klien.
  void setFilter(ClientFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  /// Menghapus pesan error.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Menambahkan klien baru.
  Future<bool> createClient({
    required String email,
    required String namaPasangan1,
    required String namaPasangan2,
    required String kontak,
    String? userId,
  }) async {
    _setSaving(true);

    try {
      await _repository.createClient(
        email: email,
        namaPasangan1: namaPasangan1,
        namaPasangan2: namaPasangan2,
        kontak: kontak,
      );

      _errorMessage = null;
      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _setSaving(false);
    }
  }

  /// Memperbarui data klien.
  Future<bool> updateClient(Client client) async {
    _setSaving(true);

    try {
      await _repository.updateClient(client);

      _errorMessage = null;
      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _setSaving(false);
    }
  }

  /// Menonaktifkan klien.
  Future<bool> deactivateClient(String clientId) async {
    _setSaving(true);

    try {
      await _repository.deactivateClient(clientId);

      _errorMessage = null;
      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _setSaving(false);
    }
  }

  void _setSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  String _getErrorMessage(Object error) {
    return error.toString().replaceFirst(
      'ClientRepositoryException: ',
      '',
    );
  }

  @override
  void dispose() {
    _clientsSubscription?.cancel();
    super.dispose();
  }
}