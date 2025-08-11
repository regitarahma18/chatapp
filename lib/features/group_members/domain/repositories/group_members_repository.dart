import '../entities/group_member_entity.dart';

abstract class GroupMembersRepository {
  Future<List<GroupMemberEntity>> fetchGroupMembers(String groupId);
}