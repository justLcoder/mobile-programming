import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final count = state is FavouritesLoaded ? state.count : 0;
        return Scaffold(
          appBar: AppBar(title: Text('Favourites ($count)')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search by first or last name',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: context.read<FavouritesCubit>().search,
                ),
              ),
              Expanded(
                child: switch (state) {
                  FavouritesLoading() =>
                    const Center(child: CircularProgressIndicator()),
                  FavouritesLoaded(:final people, :final query) when people.isEmpty =>
                    Center(
                      child: Text(query.isEmpty
                          ? 'No favourites yet. Tap a star to add one.'
                          : 'No favourites match "$query".'),
                    ),
                  FavouritesLoaded(:final people) => ListView.builder(
                      itemCount: people.length,
                      itemBuilder: (context, index) {
                        final person = people[index];
                        return Dismissible(
                          key: ValueKey(person.uuid),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) {
                            context.read<FavouritesCubit>().remove(person.uuid);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('${person.fullName} removed')),
                            );
                          },
                          child: PersonTile(
                            person: person,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => DetailsScreen(person: person),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
