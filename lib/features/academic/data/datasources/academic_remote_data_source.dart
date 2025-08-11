import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/fakultas_model.dart';
import '../models/prodi_model.dart';

class AcademicRemoteDataSource {
  final String baseUrl = 'http://10.0.2.2:5000/academic';
  final _storage = FlutterSecureStorage();

  Future<List<FakultasModel>> fetchFakultas() async {
    final token = await _storage.read(key: 'token') ?? '';
    final response = await http.get(
      Uri.parse('$baseUrl/fakultas'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => FakultasModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch fakultas');
    }
  }

  Future<List<ProdiModel>> fetchProdiByFakultas(String fakultasId) async {
    //final token = await _storage.read(key: 'token') ?? '';
    final response = await http.get(
      Uri.parse('$baseUrl/fakultas/$fakultasId/prodi'),
      //headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => ProdiModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch prodi');
    }
  }
}
