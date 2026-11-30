import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';
import 'favourites_state.dart';

export 'favourites_state.dart';

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    final all = await _db.all();
    final shown = _query.isEmpty ? all : await _db.search(_query);
    final count = await _db.count();
    if (isClosed) return;
    emit(FavouritesLoaded(
      people: shown,
      uuids: {for (final p in all) p.uuid},
      notes: {for (final p in all) p.uuid: p.note},
      count: count,
      query: _query,
    ));
  }

  Future<void> search(String text) {
    _query = text.trim();
    return load();
  }

  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  /// Used by swipe to delete: the row leaves the list at once,
  /// before the database answers, as Dismissible requires.
  Future<void> remove(String uuid) async {
    final current = state;
    if (current is FavouritesLoaded) {
      emit(FavouritesLoaded(
        people: current.people.where((p) => p.uuid != uuid).toList(),
        uuids: {...current.uuids}..remove(uuid),
        count: current.count - 1,
        notes: current.notes,
        query: current.query,
      ));
    }
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String? note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}
