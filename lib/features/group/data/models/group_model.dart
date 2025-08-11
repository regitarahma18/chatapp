import '../../domain/entities/group_entity.dart';

class GroupModel extends GroupEntity {
  GroupModel({required String id, required String name, required String type, String? lastMessage,
    String? lastMessageSender,
    String? lastMessageTime,})
      : super(id: id, name: name, type: type, lastMessage: lastMessage,
    lastMessageSender: lastMessageSender,
    lastMessageTime: lastMessageTime, );

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      lastMessage: json['last_message'],
      lastMessageSender: json['last_message_sender'],
      lastMessageTime: json['last_message_time'],

    );
  }
}