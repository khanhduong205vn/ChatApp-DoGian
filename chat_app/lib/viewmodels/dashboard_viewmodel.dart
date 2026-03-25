import 'package:flutter/foundation.dart';
import '../services/db_service.dart';

/// DashboardViewModel - xử lý logic dashboard
class DashboardViewModel extends ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Stats data
  int _totalUsers = 0;
  int get totalUsers => _totalUsers;

  int _totalMessages = 0;
  int get totalMessages => _totalMessages;

  int _totalConversations = 0;
  int get totalConversations => _totalConversations;

  int _todayMessages = 0;
  int get todayMessages => _todayMessages;

  /// Tải dữ liệu thống kê
  Future<void> loadStats() async {
    _setLoading(true);
    _clearError();

    try {
      final users = await DBService.getAllUsers();
      final messageStats = await DBService.getMessageStats();

      _totalUsers = users.length;
      _totalMessages = messageStats['totalMessages'] ?? 0;
      _totalConversations = messageStats['totalConversations'] ?? 0;
      _todayMessages = messageStats['todayMessages'] ?? 0;
    } catch (e) {
      _setError('Lỗi tải dữ liệu: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh dữ liệu
  Future<void> refresh() async {
    await loadStats();
  }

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
