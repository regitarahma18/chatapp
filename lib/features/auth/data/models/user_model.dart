import 'package:new_chatapp/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required String id,
    required String username,
    required String email,
    required String token,
    String? prodiId,
    String? role,

}) : super(id: id, username: username, email: email, token: token, prodiId: prodiId,  role: role,);

  factory UserModel.fromJson(Map<String, dynamic> json){
    return UserModel(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      token: json['token'],
      prodiId: json['prodi_id'],
      role: json['role'],

    );
  }
}