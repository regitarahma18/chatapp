import '../datasources/group_remote_data_source.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/repositories/group_repository.dart';

class GroupRepositoryImpl implements GroupRepository {
  final GroupRemoteDataSource remoteDataSource;
  GroupRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<GroupEntity>> fetchGroups() async {
    return await remoteDataSource.fetchGroups();
  }
}