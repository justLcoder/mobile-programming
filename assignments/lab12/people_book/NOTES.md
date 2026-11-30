# Lab 12 – People Book: Lab Notes

## Part 1 – Setup and first request

**Run peek.dart twice. Are the three people the same? Remove the seed and run it twice more. What changed, and why does a seed matter for paging and for tests?**
With `seed=lab12` both runs returned the same people: Douglas Cruz, Ibralina da Mata, ایلیا قاسمی. Without a seed, each run returned three different people (Shabari Mardhekar, Nadir Nascimento, Rüdiger Rieder, then Miro Murto, Anne-Lise Brunet, Jessica Bertrand). The server also made up a new random seed each time (`3ea43c44ee5451ac`, `022c88b8431f82d1`) and returned it in `info`. Paging only makes sense on a fixed list. `page=2` only continues `page=1` if both use the same seed, otherwise you just get another random set. Tests need the same input every run, so a seed (or a saved fixture) makes the results repeatable.

**In people.json, find an object nested two levels deep, a number sent as a string, and a value usable as a unique id.**
- Two levels deep: `location.coordinates` (also `location.street` and `location.timezone`).
- A number sent as a string: `location.coordinates.latitude`, for example `"87.3217"`, and `longitude`.
- Unique id: `login.uuid`, for example `42f5dc11-3943-49d6-8f79-581949b5c22f`. (`id.value` is not usable: it can be `null`, as it is for the Iranian person in the fixture.)

**Request results=20 with nat=us,gb,nl and print the runtimeType of every postcode. Which types?**
Both `int` and `String`. US postcodes come as `int` (for example 42973). GB postcodes (for example `EH5 2SL`) and NL postcodes (for example `7032 UG`) come as `String` because they contain letters. So the model must accept both, which is why it uses `toString()`.

**Add gender=female to the seeded request. Is the filter respected together with a seed?**
No. With `seed=lab12` and `gender=female`, the 10 results were a mix of male and female, and they were the same people as without the filter (it starts Douglas Cruz, Ibralina da Mata, …). The seed takes priority and the gender filter is ignored. (`nat` was respected with the seed in the previous question.)

**Look at info. There is no total. What does that mean for a Load more button?**
`info` only has `seed`, `results`, `page` and `version`. Without a total, the app cannot know how many pages exist or when the list ends, so it cannot show "x of N" or hide the button at the end. The API generates people endlessly, so Load more simply asks for `page + 1` with the same seed and can always be shown.

## Part 2 – Models and API service

**coordinates.latitude arrives as "-69.8246". What happens with `as double`? What is the right call?**
`as double` throws at runtime: `type 'String' is not a subtype of type 'double' in type cast`. A cast does not convert a value, it only checks its type. The right call is `double.parse(value.toString())`. That parses the string, and `toString()` also keeps it working if the API ever sends a real number.

**The response contains login.password and its hashes. Why is ignoring every key you do not need the right default?**
Every field you read is one more thing that can break. If the API changes or removes it, or sends it in a different type, parsing crashes. Fields you never read cannot do that. It also keeps sensitive data like passwords and hashes out of memory, logs and the SQLite database, since you should not store what you do not need. And with `inc` the app does not even download most of them, so responses are smaller.

## Part 3 – Cubit for the people list

**Retry keeps the seed and pull to refresh changes it. Why is that the right behaviour for each?**
Retry happens after a failure. The user did not ask for different people, they just want the request that failed to go through, so the same seed brings back the same list and later pages still match it. Pull to refresh is the user asking for new data. With the same seed the API would return exactly the same people, so refresh needs a new seed to show anything new.

**Lab 11 needed a second request for details and this lab does not. What in the two APIs explains the difference?**
In Lab 11 (DummyJSON) the list response did not carry everything the details screen showed, and DummyJSON can return a single record by id (`/users/{id}`), so details made a second request. randomuser.me has no endpoint for one person, because a person exists only inside the response that generated them. But each person in the list response already contains every field (name, location, picture, dob, contact). So the app passes the `Person` object it already has to the details screen.

## Part 4 – Settings with shared_preferences

**Sort into "belongs in shared_preferences" or not, with one reason each.**
| Value | Belongs? | Reason |
|---|---|---|
| The theme | Yes | One small `bool` read at startup, which is exactly what key-value storage is for. |
| A login token | No | shared_preferences is a plain unencrypted file that anyone with root or a backup can read. Secrets go in the Android Keystore or iOS Keychain (for example `flutter_secure_storage`). |
| 500 favourite people | No | That is a list of structured records you need to sort, search, count and update one by one. Preferences have no queries and load every value into memory at startup, so this belongs in SQLite. |
| The last seed | Yes | One short `String`. It is a setting about what the user was looking at, not real data. |

**Misspell the key in one getter only. Does the compiler complain? What does the user see?**
No. A key is just a `String`, so the compiler cannot know it is wrong. The setter writes to the right key and the misspelled getter reads a key that was never written, so it gets `null` and returns the default. While the app is running the Cubit still shows the new value, but after a restart the setting is back to the default. For example, dark mode "doesn't save". Keeping keys as `static const` fields means each key is typed only once.

**With Device Explorer, find the file where your values are stored. What format is it, and what do the keys look like?**
`/data/data/com.example.people_book/shared_prefs/FlutterSharedPreferences.xml`. It is an XML file. Every key gets a `flutter.` prefix, for example `<boolean name="flutter.dark_mode" value="true" />`, `<int name="flutter.page_size" value="50" />`, `<string name="flutter.seed">…</string>`. The nationality list is stored as one `<string>` with an encoded prefix in front of the list.

**Uninstall the app and install it again. What happened to the settings?**
They were gone and the app started with the defaults (light theme, 20 per page, all nationalities, new seed). The prefs file lives in the app's private data folder, and Android deletes that folder on uninstall. (On a real phone, Android Auto Backup can sometimes restore it after a reinstall.)

## Part 5 – Favourites in SQLite

**T16 – how birthday is stored.**
As `TEXT` in ISO 8601 (`birthday.toIso8601String()`, for example `1974-12-25T11:12:23.781Z`) and read back with `DateTime.parse`. SQLite has no date type. ISO text is readable when you browse the table, keeps the exact value including the time zone, and sorts correctly as plain text. Latitude and longitude are `REAL`, and `id_value` is a nullable `TEXT`.

**Write search once with the text interpolated into the SQL string and search for O'Brien. What happens, and what does whereArgs do differently?**
With `"... WHERE first_name LIKE '%$text%'"` the apostrophe in `O'Brien` ends the SQL string early. The query becomes `LIKE '%O'Brien%'` and SQLite throws a syntax error (`near "Brien"`), so the search crashes. Worse, a user could type SQL into the box and change what the query does (SQL injection). With `whereArgs` the SQL only contains `?`, and the value is bound separately as data. SQLite never parses it as SQL, so `O'Brien` is just text and the search works.

**After T16, the app on a phone that already had the database fails with "no such column". Why? Name two ways to fix it and which is acceptable for real users.**
`onCreate` only runs when the database file does not exist. The phone already had a file made by the old `CREATE TABLE`, so the new columns were never created, while `toMap()` already tries to insert `birthday` and the others. Fix 1: uninstall the app or clear its data, which deletes the file so `onCreate` runs again. That deletes every user's favourites. Fix 2: raise `version` and add the columns in `onUpgrade` with `ALTER TABLE ... ADD COLUMN`. That keeps existing rows, and it is the only acceptable fix for an app real users have installed (it is what T19 does for `note`).

**Why does the table store the whole person and not only the uuid?**
randomuser.me cannot return one person by uuid. People exist only inside a seeded response, and the API stores nothing. With only the uuid, the app could never show the person again, and certainly not offline. Storing the whole row lets the favourites screen work in airplane mode and lets SQL search, sort and count by name, nationality or age.

**Run `SELECT nat, COUNT(*) FROM favourites GROUP BY nat` in App Inspection and paste the result.**
The query returns one row per nationality among the saved favourites, with the number of favourites for that nationality (for example `GB | 2`, `US | 1`). The grouping and counting happen in SQL, not in Dart.

## Checkpoint questions

**1. Trace one person from the HTTP response to a favourites row, and back onto the screen after a restart with no network.**
1. `PeopleApi._get` (`lib/data/people_api.dart`) gets an `http.Response` whose body is a JSON `String`. `jsonDecode` turns it into a `Map<String, dynamic>`.
2. `PeoplePage.fromJson` (`lib/models/people_page.dart`) takes the `results` list and calls `Person.fromJson` (`lib/models/person.dart`) on each nested map, which flattens it into one `Person`.
3. `PeopleCubit.load` (`lib/cubit/people_cubit.dart`) emits `PeopleLoaded` with a `List<Person>`. `PeopleScreen` and `PersonTile` draw it.
4. Tapping the star calls `FavouritesCubit.toggle(person)` (`lib/cubit/favourites_cubit.dart`), which calls `FavouritesDb.add` (`lib/data/favourites_db.dart`). That calls `person.toMap()`, giving a flat `Map<String, Object?>` with snake_case keys plus `saved_at`, and `insert` writes it as a row in the `favourites` table of `people_book.db`.
5. After a restart with no network, `main()` opens the database, and `FavouritesCubit.load` calls `FavouritesDb.all()`. `query` returns `List<Map<String, Object?>>` rows, and `Person.fromMap` turns each row back into a `Person`. The cubit emits `FavouritesLoaded`, and `FavouritesScreen` draws it. No HTTP is involved.

**2. Network, shared_preferences, SQLite: one thing each keeps and why it does not belong in the other two.**
- **Network (randomuser.me):** fresh random people. Generating people is the API's job, and they are throwaway browsing data that do not need saving.
- **shared_preferences:** theme, page size, nationalities, seed. They are a few small single values read at startup. They need no query, and a whole table for four values would be overkill.
- **SQLite:** the favourite people. The API cannot store them, and they are structured records that need searching, sorting, counting and updates per row. Preferences cannot query and would load all of them into memory as one blob.

**3. What do seed and page do together, and why does the app save the seed?**
The seed picks one fixed, endless list of generated people, and `page` (with `results`) picks a slice of that list. Same seed and same page always give the same people, so page 2 really continues page 1. The app saves the seed so that after a restart it shows the same people the user was looking at, and Load more keeps continuing that same list. Pull to refresh is the only thing that makes and saves a new seed.

**4. When does onCreate run and when does onUpgrade run? What does a user lose if your fix for a schema change is to reinstall?**
`onCreate` runs only when the database file does not exist yet (first launch or after a reinstall), and it receives the current version. `onUpgrade` runs when a file exists whose stored version is lower than the `version` passed to `openDatabase`, and it receives the old and new versions so each step can be applied in order. Reinstalling deletes the app's data folder, so the user loses every favourite and every note, along with all their settings.

**5. Why must every value in a query go through `?`, and why are preference keys constants? Give the bug each rule prevents.**
- `?`: a value written into the SQL string is parsed as SQL. `O'Brien` breaks the query with a syntax error, and typed SQL can change it (SQL injection). With `?` the value is always data.
- Constant keys: a key is only a string, so a typo compiles fine, but the read and write then use different keys. The setting silently "doesn't save" and goes back to the default after a restart. One `static const` per key means it is typed once and the compiler catches a wrong name.
