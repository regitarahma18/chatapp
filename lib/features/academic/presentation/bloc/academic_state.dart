import '../../domain/entities/fakultas_entity.dart';
import '../../domain/entities/prodi_entity.dart';

abstract class AcademicState {}

class AcademicInitial extends AcademicState {}

class AcademicLoading extends AcademicState {}

class FakultasLoaded extends AcademicState {
  final List<FakultasEntity> fakultas;
  FakultasLoaded(this.fakultas);
}

class ProdiLoading extends FakultasLoaded {
  ProdiLoading(super.fakultas);
}

class ProdiLoaded extends FakultasLoaded {
  final List<ProdiEntity> prodi;
  ProdiLoaded(super.fakultas, this.prodi);
}

class AcademicError extends AcademicState {
  final String message;
  AcademicError(this.message);
}