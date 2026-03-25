import 'package:flutter/foundation.dart';
import '../services/db_service.dart';

class ChatViewModel extends ChangeNotifier {
  List<_ConversationPreview> _conversations = [];
  List<_ConversationPreview> get conversations => _conversations;

  List<Map<String, Object?>> _messages = [];
  List<Map<String, Object?>> get messages => _messages;

  bool _loading = false;
  bool get loading => _loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Lấy danh sách cuộc trò chuyện
  Future<void> loadConversations(String userName) async {
    _setLoading(true);
    _clearError();

    try {
      final db = await DBService.database;
      final res = await db.query('messages');

      // Group messages by conversationId
      final Map<String, List<Map<String, Object?>>> grouped = {};
      for (final msg in res) {
        final convId = msg['conversationId'] as String;
        grouped.putIfAbsent(convId, () => []).add(msg);
      }

      final List<_ConversationPreview> previews = [];
      grouped.forEach((convId, msgs) {
        // Only show conversations that involve the current user
        if (!convId.contains(userName)) {
          return;
        }

        msgs.sort(
          (a, b) => (a['timestamp'] as int).compareTo(b['timestamp'] as int),
        );

        // Tên liên hệ lấy từ conversationId
        final parts = convId.split('_');
        String contactName = '';
        if (parts.length == 2) {
          contactName = parts[0] == userName ? parts[1] : parts[0];
        } else {
          contactName = convId;
        }

        final lastMsg = msgs.last;
        previews.add(
          _ConversationPreview(
            conversationId: convId,
            name: contactName,
            message: lastMsg['content'] as String,
            time: DateTime.fromMillisecondsSinceEpoch(
              lastMsg['timestamp'] as int,
            ).toLocal(),
          ),
        );
      });

      // Sort by most recent message
      previews.sort((a, b) => b.time.compareTo(a.time));

      _conversations = previews;
    } catch (e) {
      _setError('Lỗi tải cuộc trò chuyện: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Lấy danh sách tin nhắn
  Future<void> loadMessages(String conversationId) async {
    _setLoading(true);
    _clearError();

    try {
      _messages = await DBService.getMessages(conversationId);
    } catch (e) {
      _setError('Lỗi tải tin nhắn: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Gửi tin nhắn
  Future<bool> sendMessage({
    required String conversationId,
    required String sender,
    required String content,
  }) async {
    try {
      await DBService.insertMessage({
        'conversationId': conversationId,
        'sender': sender,
        'content': content,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'imagePath': null,
      });
      await loadMessages(conversationId);
      return true;
    } catch (e) {
      _setError('Gửi tin nhắn thất bại: $e');
      return false;
    }
  }

  /// Gửi ảnh
  Future<bool> sendImage({
    required String conversationId,
    required String sender,
    required String imagePath,
  }) async {
    try {
      await DBService.insertMessage({
        'conversationId': conversationId,
        'sender': sender,
        'content': '',
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'imagePath': imagePath,
      });
      await loadMessages(conversationId);
      return true;
    } catch (e) {
      _setError('Gửi ảnh thất bại: $e');
      return false;
    }
  }

  /// Xóa cuộc trò chuyện
  Future<bool> deleteConversation(String conversationId) async {
    try {
      await DBService.deleteConversation(conversationId);
      _conversations.removeWhere((c) => c.conversationId == conversationId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Xóa cuộc trò chuyện thất bại: $e');
      return false;
    }
  }

  /// Lấy tên liên hệ từ conversationId
  static String getContactName(String conversationId, String currentUserName) {
    final parts = conversationId.split('_');
    if (parts.length == 2) {
      return parts[0] == currentUserName ? parts[1] : parts[0];
    }
    return conversationId;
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

/// Helper class for conversation preview
class _ConversationPreview {
  final String conversationId;
  final String name;
  final String message;
  final DateTime time;

  _ConversationPreview({
    required this.conversationId,
    required this.name,
    required this.message,
    required this.time,
  });
}
