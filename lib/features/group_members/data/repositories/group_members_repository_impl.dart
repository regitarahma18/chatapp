import '../../domain/entities/group_member_entity.dart';
import '../../domain/repositories/group_members_repository.dart';
import '../datasources/group_members_remote_data_source.dart';

class GroupMembersRepositoryImpl implements GroupMembersRepository {
  final GroupMembersRemoteDataSource remoteDataSource;

  GroupMembersRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<GroupMemberEntity>> fetchGroupMembers(String groupId) async {
    return await remoteDataSource.fetchGroupMembers(groupId);
  }
}
