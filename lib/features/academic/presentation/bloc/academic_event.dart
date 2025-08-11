abstract class AcademicEvent {}

class LoadFakultas extends AcademicEvent {}

class SelectFakultas extends AcademicEvent {
  final String fakultasId;
  SelectFakultas(this.fakultasId);
}