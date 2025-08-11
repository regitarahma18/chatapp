class GroupEntity {
  final String id;
  final String name;
  final String type;
  final String? lastMessage;
  final String? lastMessageSender;
  final String? lastMessageTime;


  GroupEntity({required this.id, required this.name, required this.type,     this.lastMessage,
    this.lastMessageSender,
    this.lastMessageTime, });
}