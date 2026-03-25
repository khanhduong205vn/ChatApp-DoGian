import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/db_service.dart';

/// AuthViewModel - xử lý logic đăng nhập, đăng ký
class AuthViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Đăng nhập
  Future<UserModel?> login(
    String email,
    String password, {
    bool admin = false,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final user = await DBService.login(email, password, admin: admin);
      return user;
    } catch (e) {
      _setError('Đăng nhập thất bại: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Đăng ký tài khoản mới
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    bool isAdmin = false,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Kiểm tra email đã tồn tại chưa
      final existingUser = await DBService.getUserByEmail(email);
      if (existingUser != null) {
        _setError('Email đã tồn tại!');
        return false;
      }

      // Tạo user mới
      final user = UserModel(
        name: name,
        email: email,
        password: password,
        isAdmin: isAdmin,
      );

      await DBService.insertUser(user);
      return true;
    } catch (e) {
      _setError('Đăng ký thất bại: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Kiểm tra email đã tồn tại chưa
  Future<bool> checkEmailExists(String email) async {
    try {
      final user = await DBService.getUserByEmail(email);
      return user != null;
    } catch (e) {
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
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
