import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String? id;
  final String text;
  final bool isUser;
  final DateTime time;

  Message({
    this.id,
    required this.text,
    required this.isUser,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'time': Timestamp.fromDate(time),
    };
  }

  factory Message.fromMap(String id, Map<String, dynamic> map) {
    return Message(
      id: id,
      text: map['text'] ?? '',
      isUser: map['isUser'] ?? true,
      time: (map['time'] as Timestamp).toDate(),
    );
  }
}
