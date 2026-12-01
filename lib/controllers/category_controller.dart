import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category_model.dart';
import 'auth_controller.dart';
import 'task_controller.dart';

/// CONTROLLER: add, rename, delete and reorder task categories.
class CategoryController extends ChangeNotifier {
  CategoryController._();
  static final CategoryController instance = CategoryController._();

  static const defaults = ['Personal', 'Work', 'Home', 'Wishlist', 'Birthday plan'];

  List<CategoryModel> _all = [];

  Future<void> init() async {
    await refresh();
  }

  Future<void> refresh() async {
    final userId = AuthController.instance.currentUser?.id;
    if (userId == null) {
      _all = [];
      notifyListeners();
      return;
    }
    try {
      final rows = await Supabase.instance.client
          .from('task_categories')
          .select('id, name, sort_order, owner_id')
          .or('owner_id.is.null,owner_id.eq.$userId')
          .order('sort_order', ascending: true);
      _all = (rows as List).map((row) {
        final map = Map<String, dynamic>.from(row as Map);
        return CategoryModel(
          id: map['id'] as String,
          owner: (map['owner_id'] as String?) ?? '',
          name: map['name'] as String,
          order: map['sort_order'] as int? ?? 0,
        );
      }).toList();
    } on PostgrestException catch (_) {
      _all = [];
    }
    notifyListeners();
  }

  String get _me => AuthController.instance.currentUser?.id ?? '';

  List<CategoryModel> get categories {
    final l = _all.where((c) => c.owner == '' || c.owner == _me).toList();
    l.sort((a, b) => a.order.compareTo(b.order));
    return l;
  }

  /// Category names in order (the defaults until the account has its own).
  List<String> get names {
    final l = _all.map((c) => c.name).toList();
    if (l.isEmpty) return defaults;
    final seen = <String>{};
    return l.where((name) => seen.add(name.toLowerCase())).toList();
  }

  String nameFor(String id) {
    for (final category in _all) {
      if (category.id == id) return category.name;
    }
    return id;
  }

  /// Gives a new account the default categories. Safe to call many times.
  Future<void> ensureDefaults() async {
    if (_me.isEmpty) return;
    await refresh();
  }

  bool _exists(String name, {String? exceptId}) => categories.any((c) =>
      c.id != exceptId && c.name.toLowerCase() == name.trim().toLowerCase());

  /// Returns an error message, or null if added.
  Future<String?> add(String name) async {
    final n = name.trim();
    if (n.isEmpty) return 'Please enter a name';
    if (_exists(n)) return '"$n" already exists';
    try {
      await Supabase.instance.client.from('task_categories').insert({
        'id': '${DateTime.now().microsecondsSinceEpoch}_custom',
        'owner_id': _me,
        'name': n,
        'sort_order': categories.length,
      });
      await refresh();
    } on PostgrestException catch (e) {
      return e.message;
    }
    return null;
  }

  /// Returns an error message, or null if renamed. Its tasks follow the rename.
  Future<String?> rename(String id, String name) async {
    final n = name.trim();
    if (n.isEmpty) return 'Please enter a name';
    if (_exists(n, exceptId: id)) return '"$n" already exists';
    final i = _all.indexWhere((c) => c.id == id && c.owner == _me);
    if (i == -1) return 'Category not found';
    final oldId = _all[i].id;
    try {
      await Supabase.instance.client.from('task_categories').update({
        'name': n,
      }).eq('id', oldId).eq('owner_id', _me);
      await TaskController.instance.renameCategory(oldId, oldId);
      await refresh();
    } on PostgrestException catch (e) {
      return e.message;
    }
    return null;
  }

  /// Returns an error message, or null if deleted. Its tasks move to the
  /// first remaining category.
  Future<String?> delete(String id) async {
    final list = categories;
    if (list.length <= 1) return 'You need at least one category';
    final gone = list.firstWhere((c) => c.id == id);
    final target = list.firstWhere((c) => c.id != id);
    await TaskController.instance.renameCategory(gone.id, target.id);
    await Supabase.instance.client.from('task_categories').delete()
        .eq('id', id).eq('owner_id', _me);
    await refresh();
    return null;
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    final l = categories.where((c) => c.owner == _me).toList();
    if (newIndex > oldIndex) newIndex -= 1;
    final item = l.removeAt(oldIndex);
    l.insert(newIndex, item);
    for (var i = 0; i < l.length; i++) {
      if (l[i].owner == _me) {
        await Supabase.instance.client.from('task_categories').update({
          'sort_order': i,
        }).eq('id', l[i].id).eq('owner_id', _me);
      }
    }
    await refresh();
  }

  /// Replace this account's categories with [names] (used by backup import).
  Future<void> replaceNames(List<String> names) async {
    final clean = <String>[];
    for (final n in names) {
      final t = n.trim();
      if (t.isNotEmpty && !clean.map((c) => c.toLowerCase()).contains(t.toLowerCase())) {
        clean.add(t);
      }
    }
    if (clean.isEmpty) return;
    for (final c in categories.where((c) => c.owner == _me).toList()) {
      await Supabase.instance.client.from('task_categories').delete()
          .eq('id', c.id).eq('owner_id', _me);
    }
    for (var i = 0; i < clean.length; i++) {
      await Supabase.instance.client.from('task_categories').insert({
        'id': '${DateTime.now().microsecondsSinceEpoch}_$i',
        'owner_id': _me,
        'name': clean[i],
        'sort_order': i,
      });
    }
    await refresh();
  }
}
