import 'package:flutter/material.dart';
import '../controllers/task_controller.dart';
import '../widgets/task_tile.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = TaskController.instance;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context)),
                  Expanded(
                    child: TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                          hintText: 'Search task...',
                          prefixIcon: Icon(Icons.search)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: c,
                builder: (context, _) {
                  final results = c.search(_query);
                  if (results.isEmpty) {
                    return const Center(child: Text('No tasks found'));
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: results.map((t) => TaskTile(task: t)).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
