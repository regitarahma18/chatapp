import '../entities/group_member_entity.dart';
import '../repositories/group_members_repository.dart';

class FetchGroupMembersUseCase {
  final GroupMembersRepository repository;

  FetchGroupMembersUseCase(this.repository);

  Future<List<GroupMemberEntity>> call(String groupId) async {
    return repository.fetchGroupMembers(groupId);
  }
}