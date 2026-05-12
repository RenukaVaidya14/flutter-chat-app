class MessageModel {
  final String senderId;
  final String receiverId;
  final String message;
  final String time;

  MessageModel({
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'message': message,
      'time': time,
    };
  }
}