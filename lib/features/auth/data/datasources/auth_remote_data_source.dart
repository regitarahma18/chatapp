import 'dart:convert';
import 'package:new_chatapp/features/auth/data/models/user_model.dart';
import 'package:http/http.dart' as http;

class AuthRemoteDataSource {
  final String baseUrl = 'http://10.0.2.2:5000/auth';

  Future<UserModel> login({required String email, required String password}) async {
    final response = await http.post(
        Uri.parse('$baseUrl/login'),
        body: jsonEncode({'email': email, 'password': password}),
        headers: {'Content-Type': 'application/json'}
    );

    return UserModel.fromJson(jsonDecode(response.body)['user']);
  }

  Future<UserModel> register({required String username, required String email, required String password, required String prodiId, required String role}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'prodi_id': prodiId, // Kirim prodi_id
        'role': role,
      }),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode >= 400) {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['error'] ?? 'Failed to register');
    }

    return UserModel.fromJson(jsonDecode(response.body)['user']);
  }
}