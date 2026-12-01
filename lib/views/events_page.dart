import 'package:flutter/material.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/event_controller.dart';
import '../core/app_colors.dart';
import '../widgets/event_card.dart';
import 'event_form_page.dart';

/// Upcoming / Past events.
class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  bool _showUpcoming = true;

  void _create() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const EventFormPage()),
  );

  Widget _empty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_outlined,
            size: 64,
            color: AppColors.green300,
          ),
          const SizedBox(height: 8),
          Text(
            _showUpcoming ? 'No upcoming events.' : 'No past events yet.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.green800,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          EventController.instance,
          AttendanceController.instance,
        ]),
        builder: (context, _) {
          final ec = EventController.instance;
          final ac = AttendanceController.instance;
          final list = _showUpcoming ? ec.upcoming : ec.past;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Upcoming')),
                  ButtonSegment(value: false, label: Text('Past')),
                ],
                selected: {_showUpcoming},
                onSelectionChanged: (s) =>
                    setState(() => _showUpcoming = s.first),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty) _empty(),
              for (var i = 0; i < list.length; i++)
                EventCard(
                  event: list[i],
                  highlight: _showUpcoming && i == 0,
                  attended: _showUpcoming ? null : ac.countFor(list[i].id),
                ),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: _create,
                icon: const Icon(Icons.add),
                label: const Text('Create new event'),
              ),
            ],
          );
        },
      ),
    );
  }
}
