import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

/// Shows and edits the note of a favourite. Hidden for non-favourites.
class NoteTile extends StatelessWidget {
  const NoteTile({super.key, required this.person});

  final Person person;

  Future<void> _edit(BuildContext context, String? current) async {
    final controller = TextEditingController(text: current ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Note'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Write a short note'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && context.mounted) {
      await context.read<FavouritesCubit>().updateNote(person.uuid, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        if (state is! FavouritesLoaded || !state.contains(person.uuid)) {
          return const SizedBox.shrink();
        }
        final note = state.notes[person.uuid];
        return ListTile(
          leading: const Icon(Icons.sticky_note_2),
          title: Text(note ?? 'Add a note'),
          subtitle: note == null ? null : const Text('Note'),
          trailing: const Icon(Icons.edit),
          onTap: () => _edit(context, note),
        );
      },
    );
  }
}
