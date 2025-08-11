import 'package:flutter/cupertino.dart';

@immutable
abstract class SearchEvent {}

// Event ini akan dipicu saat pengguna mengetik di kolom pencarian
class PerformSearch extends SearchEvent {
  final String query;

  PerformSearch(this.query);
}
