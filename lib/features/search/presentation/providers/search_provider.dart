import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/config/providers.dart';
import '../../../places/domain/models/place.dart';
import '../../domain/models/search_result.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.results = const [],
    this.isLoading = false,
    this.error,
    this.history = const [],
  });

  final String query;
  final List<SearchResult> results;
  final bool isLoading;
  final String? error;
  final List<String> history;

  SearchState copyWith({
    String? query,
    List<SearchResult>? results,
    bool? isLoading,
    String? error,
    List<String>? history,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      history: history ?? this.history,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier(this._ref) : super(const SearchState()) {
    _loadHistory();
  }

  final Ref _ref;

  void _loadHistory() {
    final prefs = _ref.read(sharedPreferencesProvider);
    final history = prefs.getStringList('search_history') ?? [];
    state = state.copyWith(history: history);
  }

  Future<void> search(String query, {LatLng? userLocation}) async {
    state = state.copyWith(query: query, isLoading: true, error: null);
    try {
      final repo = _ref.read(searchRepositoryProvider);
      final results = await repo.search(query, userLocation: userLocation);
      state = state.copyWith(results: results, isLoading: false);
      await _saveHistory(query);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _saveHistory(String query) async {
    if (query.trim().length < 2) return;
    final prefs = _ref.read(sharedPreferencesProvider);
    final history = List<String>.from(state.history);
    history.remove(query);
    history.insert(0, query);
    if (history.length > 10) history.removeLast();
    await prefs.setStringList('search_history', history);
    state = state.copyWith(history: history);
  }

  void clear() {
    state = const SearchState();
    _loadHistory();
  }
}

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>(
  (ref) => SearchNotifier(ref),
);

final selectedSearchPlaceProvider = StateProvider<Place?>((ref) => null);
