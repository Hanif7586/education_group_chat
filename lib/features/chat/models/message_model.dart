class Message {
  final String id;
  final String senderId;
  final String text;
  final int timestamp;
  final bool isSeen;

  Message({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isSeen = false,
  });

  factory Message.fromMap(Map<dynamic, dynamic> map, String id) {
    return Message(
      id: id,
      senderId: map['senderId'] ?? '',
      text: map['text'] ?? '',
      timestamp: map['timestamp'] ?? 0,
      isSeen: map['isSeen'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'timestamp': timestamp,
      'isSeen': isSeen,
    };
  }
}
