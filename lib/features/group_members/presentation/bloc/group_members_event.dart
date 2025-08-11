abstract class GroupMembersEvent {}

class LoadGroupMembers extends GroupMembersEvent {
  final String groupId;
  LoadGroupMembers(this.groupId);
}