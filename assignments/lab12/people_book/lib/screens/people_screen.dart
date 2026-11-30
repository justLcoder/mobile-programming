import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../widgets/favourite_button.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          IconButton(
            tooltip: 'Favourites',
            icon: const Icon(Icons.star),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FavouritesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) => switch (state) {
          PeopleLoading() => const Center(child: CircularProgressIndicator()),
          PeopleError(:final message) => _ErrorView(
              message: message,
              onRetry: () => context.read<PeopleCubit>().retry(),
            ),
          PeopleLoaded() => _PeopleList(state: state),
        },
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.state});

  final PeopleLoaded state;

  @override
  Widget build(BuildContext context) {
    final people = state.people;
    return RefreshIndicator(
      onRefresh: () => context.read<PeopleCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: people.length + 1,
        itemBuilder: (context, index) {
          if (index == people.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: state.loadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        onPressed: () => context.read<PeopleCubit>().loadMore(),
                        child: Text('Load more (${people.length} shown)'),
                      ),
              ),
            );
          }
          final person = people[index];
          return PersonTile(
            person: person,
            trailing: FavouriteButton(person: person),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => DetailsScreen(person: person)),
            ),
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
