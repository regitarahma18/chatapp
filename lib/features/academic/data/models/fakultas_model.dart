import '../../domain/entities/fakultas_entity.dart';

class FakultasModel extends FakultasEntity {
  FakultasModel({required String id, required String namaFakultas})
      : super(id: id, namaFakultas: namaFakultas);

  factory FakultasModel.fromJson(Map<String, dynamic> json) {
    return FakultasModel(
      id: json['id'],
      namaFakultas: json['nama_fakultas'],
    );
  }
}