import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

const _nationalityCodes = ['US', 'GB', 'FR', 'DE', 'ES', 'NL', 'BR', 'TR'];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: cubit.setDarkMode,
              ),
              const Divider(),
              const ListTile(title: Text('People per page')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 10, label: Text('10')),
                    ButtonSegment(value: 20, label: Text('20')),
                    ButtonSegment(value: 50, label: Text('50')),
                  ],
                  selected: {settings.pageSize},
                  onSelectionChanged: (s) => cubit.setPageSize(s.first),
                ),
              ),
              const Divider(),
              const ListTile(
                title: Text('Nationalities'),
                subtitle: Text('None selected means all'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final code in _nationalityCodes)
                      FilterChip(
                        label: Text(code),
                        selected: settings.nationalities.contains(code),
                        onSelected: (_) => cubit.toggleNationality(code),
                      ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset settings'),
                  onPressed: () async {
                    await cubit.reset();
                    // Reset also forgets the seed, so load a fresh list.
                    if (context.mounted) context.read<PeopleCubit>().load();
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
