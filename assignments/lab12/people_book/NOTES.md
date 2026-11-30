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
