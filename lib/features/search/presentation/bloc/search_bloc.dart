import 'dart:async';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:new_chatapp/features/search/domain/entities/search_result_entity.dart';
import 'package:new_chatapp/features/search/presentation/bloc/search_event.dart';
import 'package:new_chatapp/features/search/presentation/bloc/search_state.dart';
import 'package:rxdart/rxdart.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final _storage = const FlutterSecureStorage();
  // Ganti dengan base URL backend Anda
  final String _baseUrl = 'http://10.0.2.2:3000';

  SearchBloc() : super(SearchInitial()) {
    on<PerformSearch>(
      _onPerformSearch,
      // Menambahkan debounce untuk mencegah API call berlebihan saat mengetik
      transformer: (events, mapper) => events
          .debounceTime(const Duration(milliseconds: 500))
          .switchMap(mapper),
    );
  }

  Future<void> _onPerformSearch(PerformSearch event, Emitter<SearchState> emit) async {
    if (event.query.trim().isEmpty) {
      emit(SearchLoaded([]));
      return;
    }

    emit(SearchLoading());

    try {
      final token = await _storage.read(key: 'token');
      if (token == null) {
        emit(SearchError("Sesi berakhir. Silakan login kembali."));
        return;
      }

      // Sebaiknya pindahkan logika API call ini ke dalam file service/repository
      final response = await http.get(
        Uri.parse('$_baseUrl/api/search?q=${event.query}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final results = data.map((json) => SearchResultEntity.fromJson(json)).toList();
        emit(SearchLoaded(results));
      } else {
        emit(SearchError("Gagal mencari: ${response.body}"));
      }
    } catch (e) {
      emit(SearchError("Terjadi kesalahan: ${e.toString()}"));
    }
  }
}
