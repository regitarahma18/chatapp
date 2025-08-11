import '../datasources/group_chat_remote_data_source.dart';
import '../../domain/entities/group_message_entity.dart';
import '../../domain/repositories/group_chat_repository.dart';

class GroupChatRepositoryImpl implements GroupChatRepository {
  final GroupChatRemoteDataSource remoteDataSource;
  GroupChatRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<GroupMessageEntity>> fetchGroupMessages(String groupId) async {
    return await remoteDataSource.fetchGroupMessages(groupId);
  }
}