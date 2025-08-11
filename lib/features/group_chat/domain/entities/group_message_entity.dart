class GroupMessageEntity {
  final String id;
  final String? groupId;
  final String senderId;
  final String senderName;
  final String content;
  final String createdAt;

  GroupMessageEntity({
    required this.id,
    this.groupId,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.createdAt,
  });
}
