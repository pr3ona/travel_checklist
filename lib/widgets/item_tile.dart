import 'package:flutter/material.dart';
import '../models/checklist_item.dart';
import 'frosted_dialog.dart';

class ItemTile extends StatefulWidget {
  final ChecklistItem item;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onAddSubItem;
  final void Function(String subItemId) onToggleSubItem;
  final void Function(String subItemId) onDeleteSubItem;
  final void Function(String subItemId, String newTitle) onEditSubItem;

  const ItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onAddSubItem,
    required this.onToggleSubItem,
    required this.onDeleteSubItem,
    required this.onEditSubItem,
  });

  @override
  State<ItemTile> createState() => _ItemTileState();
}

class _ItemTileState extends State<ItemTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final hasSubItems = item.hasSubItems;

    return Column(
      children: [
        Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            color: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => widget.onDelete(),
          child: GestureDetector(
          onLongPress: () => _showOptions(context),
          child: CheckboxListTile(
            value: item.isChecked,
            onChanged: widget.onToggle,
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: item.isChecked
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: Colors.white54,
                          )
                        : const TextStyle(color: Colors.white),
                  ),
                ),
                if (hasSubItems)
                  Text(
                    '${item.checkedSubCount}/${item.subItems.length}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                  ),
                IconButton(
                  icon: Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: Colors.white70,
                  ),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
        ),
        if (_expanded) ...[
          ...item.subItems.map((sub) => Dismissible(
                key: ValueKey(sub.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => widget.onDeleteSubItem(sub.id),
                child: _SubItemTile(
                  sub: sub,
                  onToggle: (_) => widget.onToggleSubItem(sub.id),
                  onEdit: () => _showEditSubDialog(context, sub.id, sub.title),
                  onDelete: () => widget.onDeleteSubItem(sub.id),
                ),
              )),
          Padding(
            padding: const EdgeInsets.only(left: 56, right: 16, bottom: 4),
            child: InkWell(
              onTap: () => _showAddSubDialog(context),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Row(
                  children: [
                    const Icon(Icons.add, size: 16, color: Colors.teal),
                    const SizedBox(width: 4),
                    Text(
                      'Add sub-item',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.teal),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                widget.onEdit();
              },
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Add sub-item'),
              onTap: () {
                Navigator.pop(context);
                _showAddSubDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                widget.onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSubDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => FrostedDialog(
        title: 'Add to ${widget.item.title}',
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: frostedInputDecoration('e.g. Shampoo'),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white.withAlpha(60)),
            onPressed: () {
              final title = controller.text.trim();
              if (title.isNotEmpty) {
                widget.onAddSubItem(title);
                setState(() => _expanded = true);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditSubDialog(BuildContext context, String subId, String current) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (ctx) => FrostedDialog(
        title: 'Edit sub-item',
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: frostedInputDecoration(''),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white.withAlpha(60)),
            onPressed: () {
              final title = controller.text.trim();
              if (title.isNotEmpty) {
                widget.onEditSubItem(subId, title);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _SubItemTile extends StatelessWidget {
  final ChecklistItem sub;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SubItemTile({
    required this.sub,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showOptions(context),
      child: Padding(
        padding: const EdgeInsets.only(left: 24),
        child: CheckboxListTile(
          value: sub.isChecked,
          onChanged: onToggle,
          dense: true,
          title: Text(
            sub.title,
            style: sub.isChecked
                ? const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: Colors.white54,
                    fontSize: 14,
                  )
                : const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                onEdit();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
