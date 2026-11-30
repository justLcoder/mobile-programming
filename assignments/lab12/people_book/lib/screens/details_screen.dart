import 'package:flutter/material.dart';

import '../models/person.dart';
import '../widgets/favourite_button.dart';
import '../widgets/note_tile.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person;

  String _date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  @override
  Widget build(BuildContext context) {
    final p = person;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.fullName),
        actions: [FavouriteButton(person: p)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                p.picture,
                width: 128,
                height: 128,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(
                  width: 128,
                  height: 128,
                  child: Icon(Icons.person, size: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(p.fullName,
                style: Theme.of(context).textTheme.headlineSmall),
          ),
          const SizedBox(height: 12),
          NoteTile(person: p),
          ListTile(leading: const Icon(Icons.email), title: Text(p.email)),
          ListTile(leading: const Icon(Icons.phone), title: Text(p.phone)),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text('${p.city}, ${p.country}'),
            subtitle: Text('Postcode ${p.postcode} · ${p.nat}'),
          ),
          ListTile(
            leading: const Icon(Icons.cake),
            title: Text(_date(p.birthday)),
            subtitle: Text('${p.age} years old'),
          ),
          ListTile(
            leading: const Icon(Icons.place),
            title: Text('${p.latitude}, ${p.longitude}'),
            subtitle: const Text('Latitude, longitude'),
          ),
          if (p.idValue != null)
            ListTile(leading: const Icon(Icons.badge), title: Text(p.idValue!)),
        ],
      ),
    );
  }
}
