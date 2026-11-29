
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
  bool _isDisposed = false;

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

  int get activeClientCount => _clients
      .where((client) => client.status == ClientStatus.active)
      .length;

  int get inactiveClientCount => _clients
      .where((client) => client.status == ClientStatus.inactive)
      .length;

  List<Client> get filteredClients {
    final query = _searchQuery.trim().toLowerCase();

    return _clients.where((client) {
      final matchesSearch = query.isEmpty ||
          client.namaPasangan1.toLowerCase().contains(query) ||
          client.namaPasangan2.toLowerCase().contains(query) ||
          client.namaPasangan.toLowerCase().contains(query) ||
          client.email.toLowerCase().contains(query) ||
          client.kontak.toLowerCase().contains(query);

      final matchesFilter = switch (_filter) {
        ClientFilter.all => true,
        ClientFilter.active => client.status == ClientStatus.active,
        ClientFilter.inactive => client.status == ClientStatus.inactive,
      };

      return matchesSearch && matchesFilter;
    }).toList();
  }

  Future<void> loadClients() async {
    await _clientsSubscription?.cancel();

    if (_isDisposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    _clientsSubscription = _repository.watchClients().listen(
      (clients) {
        if (_isDisposed) return;

        _clients = clients;
        _isLoading = false;
        _errorMessage = null;
        _notify();
      },
      onError: (Object error) {
        if (_isDisposed) return;

        _isLoading = false;
        _errorMessage = _getErrorMessage(error);
        _notify();
      },
    );
  }

  Future<Client?> getClientById(String clientId) async {
    try {
      _errorMessage = null;

      final client = await _repository.getClientById(clientId);

      return client;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      _notify();

      return null;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _notify();
  }

  void setFilter(ClientFilter filter) {
    _filter = filter;
    _notify();
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  Future<bool> createClient({
    required String namaPasangan1,
    required String namaPasangan2,
    required String email,
    required String kontak,
  }) async {
    _setSaving(true);

    try {
      await _repository.createClient(
        namaPasangan1: namaPasangan1,
        namaPasangan2: namaPasangan2,
        email: email,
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
    _notify();
  }

  String _getErrorMessage(Object error) {
    return error
        .toString()
        .replaceFirst('ClientRepositoryException: ', '');
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _clientsSubscription?.cancel();
    super.dispose();
  }
}