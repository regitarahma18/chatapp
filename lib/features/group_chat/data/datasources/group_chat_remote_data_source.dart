import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/group_message_model.dart';

class GroupChatRemoteDataSource {
  final String baseUrl = 'http://10.0.2.2:5000';
  final _storage = FlutterSecureStorage();

  Future<List<GroupMessageModel>> fetchGroupMessages(String groupId) async {
    final token = await _storage.read(key: 'token') ?? '';
    final response = await http.get(
      Uri.parse('$baseUrl/messages/group/$groupId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => GroupMessageModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch group messages');
    }
  }
}
