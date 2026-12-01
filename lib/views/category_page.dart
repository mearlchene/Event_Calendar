import 'package:flutter/material.dart';
import '../controllers/category_controller.dart';
import '../controllers/task_controller.dart';
import '../controllers/auth_controller.dart';
import '../core/app_colors.dart';
import '../models/category_model.dart';
import '../widgets/delete_dialog.dart';

/// Add, rename, delete and reorder categories.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  Future<void> _edit(BuildContext context, {CategoryModel? category}) {
    final c = CategoryController.instance;
    return showDialog<void>(
      context: context,
      builder: (_) => _NameDialog(
        title: category == null ? 'New category' : 'Rename category',
        initial: category?.name ?? '',
        onSave: (name) =>
            category == null ? c.add(name) : c.rename(category.id, name),
      ),
    );
  }

  Future<void> _delete(BuildContext context, CategoryModel category) async {
    final ok = await showDeleteDialog(context, what: 'category');
    if (!ok) return;
    final err = await CategoryController.instance.delete(category.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(err ?? 'Category deleted. Its tasks were moved.')));
  }

  Widget _row(BuildContext context, CategoryModel c, int index) {
    final tc = TaskController.instance;
    return Padding(
      key: ValueKey(c.id),
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.drag_indicator, color: AppColors.green700),
                ),
              ),
              CircleAvatar(
                backgroundColor: AppColors.green600,
                foregroundColor: AppColors.white,
                child: Text(c.name[0].toUpperCase()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w600, color: AppColors.green900)),
                    Text('${tc.doneIn(c.id)}/${tc.totalIn(c.id)} tasks done',
                        style: TextStyle(fontSize: 12, color: AppColors.green700)),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'More options for ${c.name}',
                onSelected: (v) =>
                    v == 'edit' ? _edit(context, category: c) : _delete(context, c),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Category')),
      body: ListenableBuilder(
        listenable: Listenable.merge([CategoryController.instance, TaskController.instance]),
        builder: (context, _) {
          final list = CategoryController.instance.categories
              .where((category) => category.owner == AuthController.instance.currentUser?.id)
              .toList();
          return ReorderableListView(
            padding: const EdgeInsets.all(20),
            buildDefaultDragHandles: false,
            onReorderItem: (oldIndex, newIndex) =>
                CategoryController.instance.reorder(oldIndex, newIndex),
            header: Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('Drag to reorder. These categories appear on the Tasks screen.',
                  style: TextStyle(color: AppColors.green700)),
            ),
            footer: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.add),
                label: const Text('Create new category'),
              ),
            ),
            children: [
              for (var i = 0; i < list.length; i++) _row(context, list[i], i),
            ],
          );
        },
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String title;
  final String initial;
  final Future<String?> Function(String name) onSave;
  const _NameDialog({required this.title, required this.initial, required this.onSave});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _c = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final err = await widget.onSave(_c.text);
    if (!mounted) return;
    if (err == null) {
      Navigator.pop(context);
    } else {
      setState(() => _error = err);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(hintText: 'Category name', errorText: _error),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
