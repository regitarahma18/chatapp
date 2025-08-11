import '../../domain/entities/group_message_entity.dart';

class GroupMessageModel extends GroupMessageEntity {
  GroupMessageModel({
    required String id,
    String? groupId,
    required String senderId,
    required String senderName,
    required String content,
    required String createdAt,
  }) : super(
    id: id,
    groupId: groupId,
    senderId: senderId,
    senderName: senderName,
    content: content,
    createdAt: createdAt,
  );

  factory GroupMessageModel.fromJson(Map<String, dynamic> json) {
    return GroupMessageModel(
      id: json['id'],
      groupId: json['group_id'],
      senderId: json['sender_id'],
      senderName: json['sender_name'] ?? 'Unknown',
      content: json['content'],
      createdAt: json['created_at'],
    );
  }
}