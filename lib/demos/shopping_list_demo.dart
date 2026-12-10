import 'package:flutter/material.dart';

class ShoppingItem {
  const ShoppingItem(this.name, this.note);

  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  static const _duration = Duration(milliseconds: 350);

  final _listKey = GlobalKey<AnimatedListState>();
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _controller = TextEditingController();
  final _items = <ShoppingItem>[
    const ShoppingItem('Milk', '2 litres'),
    const ShoppingItem('Bread', 'whole wheat'),
    const ShoppingItem('Rice', '1 kg'),
  ];
  bool _grid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() => _items.insert(0, ShoppingItem(name, 'just added')));
    _controller.clear();
    if (_grid) {
      _gridKey.currentState?.insertItem(0, duration: _duration);
    } else {
      _listKey.currentState?.insertItem(0, duration: _duration);
    }
  }

  void _remove(int index) {
    if (index < 0) return;
    late final ShoppingItem removed;
    setState(() => removed = _items.removeAt(index));
    if (_grid) {
      _gridKey.currentState?.removeItem(
        index,
        (context, animation) => _removing(removed, animation),
        duration: _duration,
      );
    } else {
      _listKey.currentState?.removeItem(
        index,
        (context, animation) => _removing(removed, animation),
        duration: _duration,
      );
    }
  }

  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    while (_items.isNotEmpty && mounted) {
      _remove(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  Widget _tile(ShoppingItem item, {String? note, Widget? trailing}) => Card(
    child: ListTile(
      title: Text(item.name),
      subtitle: Text(note ?? item.note),
      trailing: trailing,
    ),
  );

  Widget _entering(ShoppingItem item, Animation<double> animation) =>
      SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: _tile(
          item,
          trailing: IconButton(
            tooltip: 'Remove ${item.name}',
            icon: const Icon(Icons.close),
            onPressed: () => _remove(_items.indexOf(item)),
          ),
        ),
      );

  Widget _removing(ShoppingItem item, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: SizeTransition(
          sizeFactor: animation,
          child: _tile(item, note: 'removing…'),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _grid ? 'Show as list' : 'Show as grid',
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _grid = !_grid),
          ),
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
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
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Add an item…'),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                if (_grid)
                  AnimatedGrid(
                    key: _gridKey,
                    initialItemCount: _items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.6,
                        ),
                    itemBuilder: (context, index, animation) =>
                        _entering(_items[index], animation),
                  )
                else
                  AnimatedList(
                    key: _listKey,
                    initialItemCount: _items.length,
                    itemBuilder: (context, index, animation) =>
                        _entering(_items[index], animation),
                  ),
                if (_items.isEmpty)
                  const Center(child: Text('Your shopping list is empty')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _items.length == 1 ? '1 item' : '${_items.length} items',
            ),
          ),
        ],
      ),
    );
  }
}
