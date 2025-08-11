import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:new_chatapp/features/contacts/data/models/contacts_model.dart';

class ContactsRemoteDataSource {
  final String baseUrl = 'http://10.0.2.2:5000';
  final _storage = FlutterSecureStorage();

  Future<List<ContactsModel>> fetchContacts() async {
    String token = await _storage.read(key: 'token') ?? '';
    final response = await http.get(
        Uri.parse('$baseUrl/contacts'),
        headers: {
          //'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        }
    );
    if(response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => ContactsModel.fromJson(json)).toList();

    } else {
      throw Exception('Failed to fetch contacts');
    }
  }

  Future <void> addContact({required String email}) async {
    String token = await _storage.read(key: 'token') ?? '';
    final response = await http.post(
        Uri.parse('$baseUrl/contacts'),
        body: jsonEncode({'contactEmail': email}),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        }
    );

    if(response.statusCode != 201) {
      throw Exception('Failed to add contact');

    }
  }

  Future<String> findOrCreateConversation(String contactId) async {
    final token = await _storage.read(key: 'token') ?? '';
    final response = await http.post(
      Uri.parse('$baseUrl/conversations/findOrCreate'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'contactId': contactId}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['conversationId'];
    } else {
      throw Exception('Failed to find or create conversation');
    }
  }

}