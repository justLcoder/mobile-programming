import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class FavouriteButton extends StatelessWidget {
  const FavouriteButton({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final isFav = state is FavouritesLoaded && state.contains(person.uuid);
        return IconButton(
          tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
          icon: Icon(isFav ? Icons.star : Icons.star_border,
              color: isFav ? Colors.amber : null),
          onPressed: () => context.read<FavouritesCubit>().toggle(person),
        );
      },
    );
  }
}
