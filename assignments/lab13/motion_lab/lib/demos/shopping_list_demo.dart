import 'package:flutter/material.dart';

class ShoppingItem {
  ShoppingItem(this.name, this.note);
  final String name;
  final String note;
}

/// T14: a shopping list built on AnimatedList (or AnimatedGrid, 2 columns).
class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 300);
  static const _clearGap = Duration(milliseconds: 80);

  // AnimatedListState and AnimatedGridState have the same insertItem /
  // removeItem API but no public common type, so there is one key each.
  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _text = TextEditingController();

  final _items = <ShoppingItem>[
    ShoppingItem('Milk', '2 litres'),
    ShoppingItem('Bread', 'whole wheat'),
    ShoppingItem('Apples', '6 green'),
    ShoppingItem('Rice', '1 kg'),
  ];
  bool _grid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _insertAt(int index) => _grid
      ? _gridKey.currentState!.insertItem(index, duration: _duration)
      : _listKey.currentState!.insertItem(index, duration: _duration);

  void _removeAt(int index, AnimatedRemovedItemBuilder builder) => _grid
      ? _gridKey.currentState!.removeItem(index, builder, duration: _duration)
      : _listKey.currentState!.removeItem(index, builder, duration: _duration);

  void _add() {
    final name = _text.text.trim();
    if (name.isEmpty) return;
    setState(() => _items.insert(0, ShoppingItem(name, 'just added')));
    _insertAt(0);
    _text.clear();
  }

  void _remove(ShoppingItem item) {
    final index = _items.indexOf(item);
    if (index < 0) return;
    setState(() => _items.removeAt(index));
    _removeAt(index, (context, animation) => _removedTile(item, animation));
  }

  Future<void> _clearAll() async {
    setState(() => _clearing = true);
    while (_items.isNotEmpty && mounted) {
      _remove(_items.first);
      await Future<void>.delayed(_clearGap);
    }
    if (mounted) setState(() => _clearing = false);
  }

  /// A new row slides in from the right.
  Widget _insertedTile(ShoppingItem item, Animation<double> animation) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: _tile(item),
    );
  }

  /// A removed row fades and shrinks, still showing its own name.
  Widget _removedTile(ShoppingItem item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: _tile(item, removing: true),
      ),
    );
  }

  Widget _tile(ShoppingItem item, {bool removing = false}) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.radio_button_unchecked),
        title: Text(item.name),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(
                tooltip: 'Remove ${item.name}',
                icon: const Icon(Icons.close),
                onPressed: () => _remove(item),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: _clearing ? null : () => setState(() => _grid = !_grid),
          ),
          TextButton(
            onPressed: count == 0 || _clearing ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: _grid
                ? AnimatedGrid(
                    key: _gridKey,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.4,
                    ),
                    initialItemCount: count,
                    itemBuilder: (context, index, animation) =>
                        _insertedTile(_items[index], animation),
                  )
                : AnimatedList(
                    key: _listKey,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    initialItemCount: count,
                    itemBuilder: (context, index, animation) =>
                        _insertedTile(_items[index], animation),
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: Theme.of(context).colorScheme.primary),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  count == 0
                      ? 'Your list is empty. Add something above.'
                      : '$count ${count == 1 ? 'item' : 'items'}',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
