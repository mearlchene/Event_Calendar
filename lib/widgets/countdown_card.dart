import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';
import '../core/task_helpers.dart';
import '../models/event_model.dart';

/// Green "Next event" card with a live countdown.
class NextEventCard extends StatefulWidget {
  final EventModel? event;
  final VoidCallback onCreate;
  final VoidCallback onOpen;
  const NextEventCard({
    super.key,
    required this.event,
    required this.onCreate,
    required this.onOpen,
  });

  @override
  State<NextEventCard> createState() => _NextEventCardState();
}

class _NextEventCardState extends State<NextEventCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _box(String n, String label) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
              color: const Color(0x33000000),
              borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Text(n,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white)),
              Text(label,
                  style: const TextStyle(fontSize: 11, color: AppColors.white)),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    if (e == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: AppColors.green50, borderRadius: BorderRadius.circular(18)),
        child: Column(
          children: [
            const Icon(Icons.event_available, size: 40, color: AppColors.green600),
            const SizedBox(height: 8),
            Text('No upcoming event',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.green800)),
            const SizedBox(height: 12),
            OutlinedButton(
                onPressed: widget.onCreate, child: const Text('Create event')),
          ],
        ),
      );
    }
    var d = e.startsAt.difference(DateTime.now());
    if (d.isNegative) d = Duration.zero;
    return Material(
      color: AppColors.green600,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onOpen,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('NEXT EVENT',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: AppColors.white)),
              const SizedBox(height: 4),
              Text(e.name,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white)),
              const SizedBox(height: 2),
              Text(
                  '${weekdayShort(e.startsAt)}, ${formatDate(e.startsAt)} · ${formatTime(e.startsAt)}',
                  style: const TextStyle(color: AppColors.white)),
              const SizedBox(height: 14),
              Row(
                children: [
                  _box(two(d.inDays), 'DAYS'),
                  _box(two(d.inHours % 24), 'HOURS'),
                  _box(two(d.inMinutes % 60), 'MIN'),
                  _box(two(d.inSeconds % 60), 'SEC'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
