import 'package:flutter/material.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/event_controller.dart';
import '../core/app_colors.dart';
import '../core/event_helpers.dart';
import '../core/task_helpers.dart';
import '../models/event_model.dart';
import 'attendance_history_page.dart';
import 'event_form_page.dart';
import 'scan_page.dart';

/// Take attendance: type the names of the people who attended an event.
/// Used as the Attendance tab, and opened directly for one event.
class AttendancePage extends StatefulWidget {
  final String? eventId;
  const AttendancePage({super.key, this.eventId});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final _name = TextEditingController();
  final _focus = FocusNode();
  String? _selectedId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.eventId;
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  EventModel? get _event {
    final ec = EventController.instance;
    final chosen = _selectedId == null ? null : ec.byId(_selectedId!);
    // Attendance is only taken for events you created.
    return (chosen != null && ec.isMine(chosen))
        ? chosen
        : ec.defaultForAttendance();
  }

  Future<void> _add(EventModel e) async {
    final err = await AttendanceController.instance.add(e.id, _name.text);
    if (!mounted) return;
    setState(() => _error = err);
    if (err == null) {
      _name.clear();
      _focus.requestFocus();
    }
  }

  Future<void> _selectEvent() async {
    final events = EventController.instance.myEvents.reversed.toList();
    final selected = await showModalBottomSheet<EventModel>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(sheetContext).size.height * 0.65,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choose an event',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return ListTile(
                      title: Text(event.name),
                      subtitle: Text(
                        '${weekdayShort(event.startsAt)}, ${formatDate(event.startsAt)} · ${formatTime(event.startsAt)}',
                      ),
                      trailing: event.id == _selectedId
                          ? const Icon(
                              Icons.check_circle,
                              color: AppColors.green600,
                            )
                          : null,
                      onTap: () => Navigator.pop(sheetContext, event),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        _selectedId = selected.id;
        _error = null;
      });
    }
  }

  Widget _selector(EventModel e) {
    return Material(
      color: AppColors.green50,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _selectEvent,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Event',
                      style: TextStyle(fontSize: 12, color: AppColors.green700),
                    ),
                    Text(
                      e.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.green900,
                      ),
                    ),
                    Text(
                      '${weekdayShort(e.startsAt)}, ${formatDate(e.startsAt)} · ${formatTime(e.startsAt)}',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.green700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: AppColors.green600),
            ],
          ),
        ),
      ),
    );
  }

  Widget _noEvents() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.event_busy_outlined,
            size: 64,
            color: AppColors.green300,
          ),
          const SizedBox(height: 8),
          Text(
            'No events yet.',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.green800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Create an event first, then take its attendance.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.green700),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            child: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EventFormPage()),
              ),
              child: const Text('Create event'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(AttendanceController ac, int i) {
    final a = ac.attendeesFor(_event!.id)[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.green600,
            foregroundColor: AppColors.white,
            child: Text(initials(a.name)),
          ),
          title: Text(
            a.name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.green900,
            ),
          ),
          subtitle: Text(
            'Checked in ${formatTime(a.checkedInAt)}${a.regId.isEmpty ? '' : ' · QR'}',
            style: TextStyle(color: AppColors.green700),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Remove ${a.name}',
            onPressed: () => ac.remove(a.id),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            EventController.instance,
            AttendanceController.instance,
          ]),
          builder: (context, _) {
            final e = _event;
            final ac = AttendanceController.instance;
            final count = e == null ? 0 : ac.countFor(e.id);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (Navigator.of(context).canPop())
                        IconButton(
                          icon: const Icon(Icons.arrow_back),
                          tooltip: 'Back',
                          onPressed: () => Navigator.pop(context),
                        ),
                      Expanded(
                        child: Text(
                          'Attendance',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green800,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.history,
                          color: AppColors.green600,
                        ),
                        tooltip: 'Attendance history',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AttendanceHistoryPage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (e == null)
                    Expanded(child: _noEvents())
                  else ...[
                    _selector(e),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ScanPage(eventId: e.id),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Scan QR code'),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Or add a participant by name',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.green700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _name,
                            focusNode: _focus,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _add(e),
                            decoration: InputDecoration(
                              hintText: 'Type a name, then tap Add',
                              errorText: _error,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(80, 56),
                          ),
                          onPressed: () => _add(e),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Attended',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.green800,
                          ),
                        ),
                        Text(
                          '$count participant${count == 1 ? '' : 's'}',
                          style: TextStyle(color: AppColors.green700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: count == 0
                          ? Center(
                              child: Text(
                                'No one added yet.',
                                style: TextStyle(color: AppColors.green700),
                              ),
                            )
                          : ListView.builder(
                              itemCount: count,
                              itemBuilder: (_, i) => _tile(ac, i),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: FilledButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Attendance saved: $count attended',
                              ),
                            ),
                          );
                          if (Navigator.of(context).canPop()) {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text('Save attendance'),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
