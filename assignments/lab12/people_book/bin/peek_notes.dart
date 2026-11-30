// Runs every experiment the Part 1 lab-notes questions ask about.
// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> fetch(Map<String, String> params) async {
  final uri = Uri.https('randomuser.me', '/api/1.4/', params);
  final response = await http.get(uri);
  return jsonDecode(response.body) as Map<String, dynamic>;
}

String names(Map<String, dynamic> json) => (json['results'] as List)
    .map((p) => '${p['name']['first']} ${p['name']['last']}')
    .join(', ');

Future<void> main() async {
  print('--- Q1: seeded, twice ---');
  print(names(await fetch({'results': '3', 'seed': 'lab12'})));
  print(names(await fetch({'results': '3', 'seed': 'lab12'})));
  print('--- Q1: no seed, twice ---');
  final a = await fetch({'results': '3'});
  print(names(a));
  print('info: ${a['info']}');
  final b = await fetch({'results': '3'});
  print(names(b));
  print('info: ${b['info']}');

  print('--- Q3: postcode types, results=20 nat=us,gb,nl ---');
  final mixed = await fetch({'results': '20', 'nat': 'us,gb,nl', 'seed': 'lab12'});
  for (final p in mixed['results'] as List) {
    final pc = p['location']['postcode'];
    print('${p['nat']}  ${pc.runtimeType.toString().padRight(6)} $pc');
  }

  print('--- Q4: seed + gender=female ---');
  final female = await fetch({'results': '10', 'seed': 'lab12', 'gender': 'female'});
  print((female['results'] as List).map((p) => p['gender']).toList());
  print(names(female));

  print('--- Q5: info ---');
  print(mixed['info']);
}
