import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.count,
    this.notes = const {},
    this.query = '',
  });

  /// What the favourites screen shows (filtered by [query]), newest first.
  final List<Person> people;

  /// Every favourite uuid, so a star anywhere knows if it is filled.
  final Set<String> uuids;

  /// Total number of favourites, from SELECT COUNT(*).
  final int count;

  /// Note per favourite uuid (null when there is none).
  final Map<String, String?> notes;

  final String query;

  bool contains(String uuid) => uuids.contains(uuid);
}
