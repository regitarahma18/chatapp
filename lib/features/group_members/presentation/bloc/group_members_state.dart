import '../../domain/entities/group_member_entity.dart';

abstract class GroupMembersState {}

class GroupMembersInitial extends GroupMembersState {}
class GroupMembersLoading extends GroupMembersState {}

class GroupMembersLoaded extends GroupMembersState {
  final List<GroupMemberEntity> members;
  GroupMembersLoaded(this.members);
}

class GroupMembersError extends GroupMembersState {
  final String message;
  GroupMembersError(this.message);
}
