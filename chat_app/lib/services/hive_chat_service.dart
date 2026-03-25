import 'package:hive/hive.dart';
import '../models/message_model.dart';

class HiveChatService {
  static const String boxName = 'messages';

  static Future<void> addMessage(
    String conversationId,
    MessageModel message,
  ) async {
    final box = await Hive.openBox<List>(boxName);
    final List<MessageModel> messages =
        box.get(conversationId)?.cast<MessageModel>() ?? [];
    messages.add(message);
    await box.put(conversationId, messages);
  }

  static Future<List<MessageModel>> getMessages(String conversationId) async {
    final box = await Hive.openBox<List>(boxName);
    return box.get(conversationId)?.cast<MessageModel>() ?? [];
  }
}
