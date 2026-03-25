import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/db_service.dart';

/// UserViewModel - xử lý logic quản lý user
class UserViewModel extends ChangeNotifier {
  List<UserModel> _users = [];
  List<UserModel> get users => _users;

  List<UserModel> _filteredUsers = [];
  List<UserModel> get filteredUsers => _filteredUsers;

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// Tải danh sách users
  Future<void> loadUsers() async {
    _setLoading(true);
    _clearError();

    try {
      _users = await DBService.getAllUsers();
      _applyFilter();
    } catch (e) {
      _setError('Lỗi tải danh sách user: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Lọc users theo search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilter();
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredUsers = List.from(_users);
    } else {
      final lowerQuery = _searchQuery.toLowerCase();
      _filteredUsers = _users
          .where(
            (user) =>
                user.name.toLowerCase().contains(lowerQuery) ||
                user.email.toLowerCase().contains(lowerQuery),
          )
          .toList();
    }
    notifyListeners();
  }

  /// Thêm user mới
  Future<bool> addUser(UserModel user) async {
    _setLoading(true);
    _clearError();

    try {
      // Kiểm tra email đã tồn tại chưa
      final existingUser = await DBService.getUserByEmail(user.email);
      if (existingUser != null) {
        _setError('Email đã tồn tại!');
        return false;
      }

      await DBService.insertUser(user);
      await loadUsers();
      return true;
    } catch (e) {
      _setError('Thêm user thất bại: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Cập nhật user
  Future<bool> updateUser(int id, UserModel user) async {
    _setLoading(true);
    _clearError();

    try {
      await DBService.updateUser(id, user);
      await loadUsers();
      return true;
    } catch (e) {
      _setError('Cập nhật user thất bại: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Xóa user
  Future<bool> deleteUser(int id) async {
    _setLoading(true);
    _clearError();

    try {
      await DBService.deleteUser(id);
      await loadUsers();
      return true;
    } catch (e) {
      _setError('Xóa user thất bại: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Lấy user theo email
  Future<UserModel?> getUserByEmail(String email) async {
    try {
      return await DBService.getUserByEmail(email);
    } catch (e) {
      return null;
    }
  }

  /// Lấy số lượng user thường
  int get regularUserCount => _users.where((u) => !u.isAdmin).length;

  /// Lấy số lượng admin
  int get adminCount => _users.where((u) => u.isAdmin).length;

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
