import '../entities/group_message_entity.dart';
import '../repositories/group_chat_repository.dart';

class FetchGroupMessagesUseCase {
  final GroupChatRepository repository;
  FetchGroupMessagesUseCase(this.repository);

  Future<List<GroupMessageEntity>> call(String groupId) async {
    return repository.fetchGroupMessages(groupId);
  }
}
