abstract class GroupChatEvent {}

class LoadGroupMessages extends GroupChatEvent {
  final String groupId;
  LoadGroupMessages(this.groupId);
}

class SendGroupMessage extends GroupChatEvent {
  final String groupId;
  final String content;
  SendGroupMessage(this.groupId, this.content);
}

// Event internal untuk menangani pesan masuk dari socket
class ReceiveNewGroupMessage extends GroupChatEvent {
  final Map<String, dynamic> messageData;
  ReceiveNewGroupMessage(this.messageData);
}