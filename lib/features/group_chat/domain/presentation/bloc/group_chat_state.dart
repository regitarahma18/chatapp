import 'package:new_chatapp/features/group_chat/domain/entities/group_message_entity.dart';

abstract class GroupChatState {}

class GroupChatLoading extends GroupChatState {}

class GroupChatLoaded extends GroupChatState {
  final List<GroupMessageEntity> messages;
  GroupChatLoaded(this.messages);
}

class GroupChatError extends GroupChatState {
  final String message;
  GroupChatError(this.message);
}