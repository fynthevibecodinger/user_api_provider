import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';

/// Provider untuk mengelola state user.
///
/// Class ini menggunakan [ChangeNotifier] untuk memberitahu
/// listener saat state berubah.
class UserProvider extends ChangeNotifier {
  final ApiService _apiService;

  UserProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // State
  List<User> _users = [];
  List<User> _filteredUsers = [];
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  // Getter
  List<User> get users => _users;
  List<User> get filteredUsers => _filteredUsers;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  bool get isEmpty => _users.isEmpty && !_isLoading && !hasError;

  /// Mengatur kata kunci pencarian dan memfilter daftar user berdasarkan nama atau email.
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _updateFilteredUsers();
    notifyListeners();
  }

  void _updateFilteredUsers() {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      _filteredUsers = List.unmodifiable(_users);
    } else {
      _filteredUsers = List.unmodifiable(
        _users.where((user) {
          return user.name.toLowerCase().contains(query) ||
              user.email.toLowerCase().contains(query);
        }),
      );
    }
  }

  /// Memuat daftar user dari API.
  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _users = await _apiService.getUsers();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      _users = [];
    } finally {
      _updateFilteredUsers();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh data user.
  Future<void> refresh() async {
    await fetchUsers();
  }

  /// Menutup resource.
  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
