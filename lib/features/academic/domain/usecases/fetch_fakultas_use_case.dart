import '../entities/fakultas_entity.dart';
import '../repositories/academic_repository.dart';

class FetchFakultasUseCase {
  final AcademicRepository repository;
  FetchFakultasUseCase(this.repository);

  Future<List<FakultasEntity>> call() async {
    return repository.fetchFakultas();
  }
}