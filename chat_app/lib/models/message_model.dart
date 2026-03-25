class MessageModel {
  final String sender;
  final String content;
  final DateTime timestamp;

  MessageModel({
    required this.sender,
    required this.content,
    required this.timestamp,
  });

  factory MessageModel.fromMap(Map<String, Object?> map) {
    return MessageModel(
      sender: map['sender'] as String,
      content: map['content'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'sender': sender,
      'content': content,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }
}
