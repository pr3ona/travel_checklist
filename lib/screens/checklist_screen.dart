import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/checklist_provider.dart';
import '../widgets/frosted_dialog.dart';
import '../widgets/item_tile.dart';

class ChecklistScreen extends StatelessWidget {
  final String checklistId;

  const ChecklistScreen({super.key, required this.checklistId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChecklistProvider>();
    final checklist =
        provider.checklists.firstWhere((c) => c.id == checklistId);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Beach sunset background
          Positioned.fill(
            child: Image.asset(
              'assets/images/beach_sunset.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withAlpha(120)),
          ),
          // Content
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                iconTheme: const IconThemeData(color: Colors.white),
                title: Text(
                  checklist.name,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                actions: [
                  TextButton.icon(
                    onPressed: () => _confirmReset(context, provider),
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label: const Text('Reset',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
              checklist.items.isEmpty
                  ? const SliverFillRemaining(
                      child: Center(
                        child: Text(
                          'No items yet.\nTap + to add one.',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.only(
                          top: 8, left: 16, right: 16, bottom: 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final item = checklist.items[index];
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                      sigmaX: 12, sigmaY: 12),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withAlpha(40),
                                      borderRadius:
                                          BorderRadius.circular(16),
                                      border: Border.all(
                                          color:
                                              Colors.white.withAlpha(60)),
                                    ),
                                    child: ItemTile(
                                      item: item,
                                      onToggle: (_) => provider.toggleItem(
                                          checklistId, item.id),
                                      onEdit: () => _showEditDialog(context,
                                          provider, item.id, item.title),
                                      onDelete: () => provider.removeItem(
                                          checklistId, item.id),
                                      onAddSubItem: (title) =>
                                          provider.addSubItem(
                                              checklistId, item.id, title),
                                      onToggleSubItem: (subId) =>
                                          provider.toggleSubItem(
                                              checklistId, item.id, subId),
                                      onDeleteSubItem: (subId) =>
                                          provider.removeSubItem(
                                              checklistId, item.id, subId),
                                      onEditSubItem: (subId, title) =>
                                          provider.updateSubItemTitle(
                                              checklistId,
                                              item.id,
                                              subId,
                                              title),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          childCount: checklist.items.length,
                        ),
                      ),
                    ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, provider),
        backgroundColor: Colors.black.withAlpha(160),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddDialog(BuildContext context, ChecklistProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => FrostedDialog(
        title: 'Add Item',
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: frostedInputDecoration('Item name'),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withAlpha(60)),
            onPressed: () {
              final title = controller.text.trim();
              if (title.isNotEmpty) {
                provider.addItem(checklistId, title);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, ChecklistProvider provider,
      String itemId, String currentTitle) {
    final controller = TextEditingController(text: currentTitle);
    showDialog(
      context: context,
      builder: (ctx) => FrostedDialog(
        title: 'Edit Item',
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
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withAlpha(60)),
            onPressed: () {
              final title = controller.text.trim();
              if (title.isNotEmpty) {
                provider.updateItemTitle(checklistId, itemId, title);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, ChecklistProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => FrostedDialog(
        title: 'Reset Checklist?',
        content: const Text(
          'This will uncheck all items.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withAlpha(60)),
            onPressed: () {
              provider.resetAll(checklistId);
              Navigator.pop(ctx);
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
