import 'package:new_chatapp/features/conversation/domain/entities/conversation_entity.dart';
import 'package:new_chatapp/features/group/domain/entities/group_entity.dart';

abstract class ConversationsState {}

class ConversationsInitial extends ConversationsState {}

class ConversationsLoading extends ConversationsState {}

class ConversationsLoaded extends ConversationsState {
  final List<ConversationEntity> conversations;
  final List<GroupEntity> groups;
  ConversationsLoaded(this.conversations, this.groups);
}

class ConversationsError extends ConversationsState {
  final String message;

  ConversationsError(this.message);
}