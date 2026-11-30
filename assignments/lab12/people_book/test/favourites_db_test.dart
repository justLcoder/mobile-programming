import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person person(String uuid, String first) => Person(
      uuid: uuid,
      firstName: first,
      lastName: 'Test',
      email: '$first@example.com',
      phone: '555-0100',
      city: 'Leeds',
      country: 'United Kingdom',
      postcode: 'LS1 1AA',
      nat: 'GB',
      age: 30,
      thumbnail: 't.jpg',
      picture: 'p.jpg',
      birthday: DateTime.utc(1996, 1, 1),
      latitude: 53.8,
      longitude: -1.55,
    );

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test('all() returns newest first and saving twice does not duplicate', () async {
    final amelia = person('a', 'Amelia');
    final lucas = person('b', 'Lucas');
    await db.add(amelia, savedAt: DateTime(2026, 1, 1));
    await db.add(lucas, savedAt: DateTime(2026, 1, 2));

    final all = await db.all();
    expect(all.map((p) => p.uuid), ['b', 'a']);
    expect(all.first.latitude, 53.8);
    expect(all.first.idValue, isNull);

    await db.add(amelia, savedAt: DateTime(2026, 1, 3));
    expect(await db.count(), 2);
  });

  test('after remove, isFavourite is false', () async {
    final p = person('a', 'Amelia');
    await db.add(p);
    expect(await db.isFavourite('a'), isTrue);

    await db.remove('a');

    expect(await db.isFavourite('a'), isFalse);
    expect(await db.count(), 0);
  });
}
