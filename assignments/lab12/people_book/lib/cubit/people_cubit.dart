import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import 'people_state.dart';

export 'people_state.dart';

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settings;

  /// The seed of the last request, so Retry can ask for the same list.
  String? _seed;

  /// Loads page 1. Without a seed it uses the one the phone remembers.
  Future<void> load({String? seed}) async {
    final useSeed = seed ?? _settings.seed;
    _seed = useSeed;
    emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(
        seed: useSeed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed) emit(PeopleError(e.message));
    }
  }

  /// After an error: same seed, same people.
  Future<void> retry() => load(seed: _seed);

  /// Pull to refresh: a new seed means new people, and it is saved.
  Future<void> refresh() async {
    final seed = DateTime.now().millisecondsSinceEpoch.toString();
    await _settings.setSeed(seed);
    await load(seed: seed);
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    emit(PeopleLoaded(current.people,
        seed: current.seed, page: current.page, loadingMore: true));
    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed) return;
      emit(PeopleLoaded([...current.people, ...next.people],
          seed: current.seed, page: next.page));
    } on ApiException {
      if (!isClosed) {
        emit(PeopleLoaded(current.people,
            seed: current.seed, page: current.page));
      }
    }
  }
}
