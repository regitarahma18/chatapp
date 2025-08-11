import '../entities/prodi_entity.dart';
import '../repositories/academic_repository.dart';

class FetchProdiUseCase {
  final AcademicRepository repository;
  FetchProdiUseCase(this.repository);

  Future<List<ProdiEntity>> call(String fakultasId) async {
    return repository.fetchProdiByFakultas(fakultasId);
  }
}