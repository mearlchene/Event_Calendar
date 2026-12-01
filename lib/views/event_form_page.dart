import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../controllers/event_controller.dart';
import '../core/task_helpers.dart';
import '../models/event_model.dart';

/// Create a new event, or edit an existing one when [event] is given.
class EventFormPage extends StatefulWidget {
  final EventModel? event;
  const EventFormPage({super.key, this.event});

  @override
  State<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  final _name = TextEditingController();
  final _venue = TextEditingController();
  final _desc = TextEditingController();
  final _fee = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  bool _saving = false;

  bool get _editing => widget.event != null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    if (e != null) {
      _name.text = e.name;
      _venue.text = e.venue;
      _desc.text = e.description;
      if (e.regFee > 0) {
        _fee.text = e.regFee % 1 == 0
            ? e.regFee.toInt().toString()
            : e.regFee.toString();
      }
      _date = DateTime(e.startsAt.year, e.startsAt.month, e.startsAt.day);
      _time = TimeOfDay.fromDateTime(e.startsAt);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _venue.dispose();
    _desc.dispose();
    _fee.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 19, minute: 0),
    );
    if (t != null) setState(() => _time = t);
  }

  void _say(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    if (_saving) return;
    if (_name.text.trim().isEmpty) {
      _say('Please enter the event name');
      return;
    }
    if (_date == null || _time == null) {
      _say('Please pick a date and a time');
      return;
    }
    final feeText = _fee.text.trim();
    final fee = feeText.isEmpty ? 0.0 : double.tryParse(feeText);
    if (fee == null || fee < 0) {
      _say('Registration fee must be a number, like 100');
      return;
    }
    final startsAt = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    final c = EventController.instance;
    setState(() => _saving = true);
    try {
      if (_editing) {
        await c.update(
          widget.event!.id,
          name: _name.text,
          startsAt: startsAt,
          venue: _venue.text,
          description: _desc.text,
          regFee: fee,
        );
      } else {
        await c.add(
          name: _name.text,
          startsAt: startsAt,
          venue: _venue.text,
          description: _desc.text,
          regFee: fee,
        );
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      setState(() => _saving = false);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(_editing ? 'Event changes saved' : 'Event created'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on PostgrestException catch (e) {
      if (mounted) _say('Could not save event: ${e.message}');
    } on ArgumentError catch (e) {
      if (mounted) _say('Could not save event: ${e.message}');
    } on StateError catch (e) {
      if (mounted) _say('Could not save event: ${e.message}');
    } finally {
      if (mounted && _saving) setState(() => _saving = false);
    }
  }

  Widget _pickerField(
    String label,
    IconData icon,
    String text,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
          child: Text(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit event' : 'New event')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Event name',
                prefixIcon: Icon(Icons.event),
              ),
            ),
          ),
          _pickerField(
            'Date',
            Icons.calendar_today,
            _date == null ? 'Select date' : formatDate(_date!),
            _pickDate,
          ),
          _pickerField(
            'Time',
            Icons.access_time,
            _time == null ? 'Select time' : _time!.format(context),
            _pickTime,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: TextField(
              controller: _venue,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Venue (optional)',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: TextField(
              controller: _fee,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Registration fee in ₱ (leave empty if free)',
                prefixIcon: Icon(Icons.payments_outlined),
                helperText:
                    'Members who register get a QR ticket once the fee is paid',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: TextField(
              controller: _desc,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                alignLabelWithHint: true,
              ),
            ),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(_editing ? 'Save changes' : 'Create event'),
          ),
        ],
      ),
    );
  }
}
