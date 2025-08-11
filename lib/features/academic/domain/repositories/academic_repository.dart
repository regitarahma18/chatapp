import '../entities/fakultas_entity.dart';
import '../entities/prodi_entity.dart';

abstract class AcademicRepository {
  Future<List<FakultasEntity>> fetchFakultas();
  Future<List<ProdiEntity>> fetchProdiByFakultas(String fakultasId);
}