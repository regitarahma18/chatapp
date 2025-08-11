class UserEntity {
  final String id;
  final String email;
  final String username;
  final String token;
  final String? prodiId;
  final String? role;


  UserEntity({required this.id, required this.username, required this.email, this.token = '', this.prodiId, this.role});

}