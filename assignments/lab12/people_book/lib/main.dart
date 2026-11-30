import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(PeopleBookApp(settings: SettingsStore(prefs)));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings});

  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settings),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => SettingsCubit(context.read<SettingsStore>())),
          BlocProvider(
            create: (context) => PeopleCubit(
              context.read<PeopleApi>(),
              context.read<SettingsStore>(),
            )..load(),
          ),
        ],
        child: BlocListener<SettingsCubit, Settings>(
          // Page size or nationalities changed: reload the list.
          listenWhen: (prev, curr) =>
              prev.pageSize != curr.pageSize ||
              !listEquals(prev.nationalities, curr.nationalities),
          listener: (context, _) => context.read<PeopleCubit>().load(),
          child: BlocBuilder<SettingsCubit, Settings>(
            buildWhen: (prev, curr) => prev.darkMode != curr.darkMode,
            builder: (context, s) => MaterialApp(
              title: 'People Book',
              theme: ThemeData(colorSchemeSeed: Colors.indigo),
              darkTheme: ThemeData(
                colorSchemeSeed: Colors.indigo,
                brightness: Brightness.dark,
              ),
              themeMode: s.darkMode ? ThemeMode.dark : ThemeMode.light,
              home: const PeopleScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
