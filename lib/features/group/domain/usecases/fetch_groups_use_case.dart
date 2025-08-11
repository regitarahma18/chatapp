import '../entities/group_entity.dart';
import '../repositories/group_repository.dart';

class FetchGroupsUseCase {
  final GroupRepository repository;
  FetchGroupsUseCase(this.repository);

  Future<List<GroupEntity>> call() async {
    return repository.fetchGroups();
  }
}