import '../../domain/entities/group_member_entity.dart';

class GroupMemberModel extends GroupMemberEntity {
  GroupMemberModel({
    required String id,
    required String username,
    required String role,
  }) : super(id: id, username: username, role: role);

  factory GroupMemberModel.fromJson(Map<String, dynamic> json) {
    return GroupMemberModel(
      id: json['id'],
      username: json['username'],
      role: json['role'] ?? 'unknown',
    );
  }
}