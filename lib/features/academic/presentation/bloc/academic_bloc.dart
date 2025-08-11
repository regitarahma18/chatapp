import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/features/academic/presentation/bloc/academic_event.dart';
import '../../domain/usecases/fetch_fakultas_use_case.dart';
import '../../domain/usecases/fetch_prodi_use_case.dart';
import 'academic_event.dart';
import 'academic_state.dart';

class AcademicBloc extends Bloc<AcademicEvent, AcademicState> {
  final FetchFakultasUseCase fetchFakultasUseCase;
  final FetchProdiUseCase fetchProdiUseCase;

  AcademicBloc({
    required this.fetchFakultasUseCase,
    required this.fetchProdiUseCase,
  }) : super(AcademicInitial()) {
    on<LoadFakultas>(_onLoadFakultas);
    on<SelectFakultas>(_onSelectFakultas);
  }

  Future<void> _onLoadFakultas(LoadFakultas event, Emitter<AcademicState> emit) async {
    emit(AcademicLoading());
    try {
      final fakultas = await fetchFakultasUseCase();
      emit(FakultasLoaded(fakultas));
    } catch (e) {
      emit(AcademicError('Failed to load fakultas list'));
    }
  }

  Future<void> _onSelectFakultas(SelectFakultas event, Emitter<AcademicState> emit) async {
    if (state is FakultasLoaded) {
      final currentState = state as FakultasLoaded;
      emit(ProdiLoading(currentState.fakultas)); // Tampilkan loading untuk prodi
      try {
        final prodi = await fetchProdiUseCase(event.fakultasId);
        emit(ProdiLoaded(currentState.fakultas, prodi));
      } catch (e) {
        emit(AcademicError('Failed to load prodi list'));
      }
    }
  }
}