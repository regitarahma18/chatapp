import '../entities/group_message_entity.dart';

abstract class GroupChatRepository {
  Future<List<GroupMessageEntity>> fetchGroupMessages(String groupId);
}
