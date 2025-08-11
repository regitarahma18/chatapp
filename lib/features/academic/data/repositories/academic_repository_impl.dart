import '../datasources/academic_remote_data_source.dart';
import '../../domain/entities/fakultas_entity.dart';
import '../../domain/entities/prodi_entity.dart';
import '../../domain/repositories/academic_repository.dart';

class AcademicRepositoryImpl implements AcademicRepository {
  final AcademicRemoteDataSource remoteDataSource;

  AcademicRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<FakultasEntity>> fetchFakultas() async {
    return await remoteDataSource.fetchFakultas();
  }

  @override
  Future<List<ProdiEntity>> fetchProdiByFakultas(String fakultasId) async {
    return await remoteDataSource.fetchProdiByFakultas(fakultasId);
  }
}
