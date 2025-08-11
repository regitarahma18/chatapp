import '../../domain/entities/prodi_entity.dart';

class ProdiModel extends ProdiEntity {
  ProdiModel({required String id, required String namaProdi})
      : super(id: id, namaProdi: namaProdi);

  factory ProdiModel.fromJson(Map<String, dynamic> json) {
    return ProdiModel(
      id: json['id'],
      namaProdi: json['nama_prodi'],
    );
  }
}