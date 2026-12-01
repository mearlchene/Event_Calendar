import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/event_controller.dart';
import '../controllers/registration_controller.dart';
import '../core/app_colors.dart';
import 'attendance_page.dart';

enum _Status { ok, already, unpaid, wrongEvent, invalid, failed }

class _Result {
  final _Status status;
  final String name;
  final String regId;
  final String message;
  const _Result(
    this.status, {
    this.name = '',
    this.regId = '',
    this.message = '',
  });
}

/// Organizer: point the camera at a participant's QR ticket. The participant's
/// name appears and they are checked in for this event.
class ScanPage extends StatefulWidget {
  final String eventId;
  const ScanPage({super.key, required this.eventId});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  _Result? _result;
  DateTime _cooldown = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void dispose() {
    _code.dispose();
    _camera.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_result != null || DateTime.now().isBefore(_cooldown)) return;
    String? raw;
    for (final b in capture.barcodes) {
      if (b.rawValue != null) {
        raw = b.rawValue;
        break;
      }
    }
    if (raw == null) return;
    await _process(raw);
  }

  /// Camera platforms only. Windows / Linux use the "paste code" box instead.
  bool get _cameraSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  final _code = TextEditingController();

  Future<void> _openManualAttendance() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: AttendancePage(eventId: widget.eventId),
    ),
  );

  Future<void> _process(String raw) async {
    final data = RegistrationController.parsePayload(raw);
    _Result res;
    if (data == null) {
      res = const _Result(_Status.invalid);
    } else if (data['event'] != widget.eventId) {
      res = const _Result(_Status.wrongEvent);
    } else {
      final reg = RegistrationController.instance.byId(data['reg']!);
      if (reg == null || reg.eventId != widget.eventId) {
        res = const _Result(_Status.invalid);
      } else if (!reg.paid) {
        res = _Result(_Status.unpaid, name: reg.name, regId: reg.id);
      } else if (AttendanceController.instance.hasCheckedIn(
        widget.eventId,
        reg.id,
      )) {
        res = _Result(_Status.already, name: reg.name, regId: reg.id);
      } else {
        try {
          final error = await AttendanceController.instance.add(
            widget.eventId,
            reg.name,
            regId: reg.id,
          );
          res = error == null
              ? _Result(_Status.ok, name: reg.name, regId: reg.id)
              : _Result(
                  _Status.failed,
                  name: reg.name,
                  regId: reg.id,
                  message: error,
                );
        } on Exception catch (error) {
          res = _Result(
            _Status.failed,
            name: reg.name,
            regId: reg.id,
            message: error.toString(),
          );
        }
      }
    }
    if (!mounted) return;
    setState(() => _result = res);
  }

  Future<void> _markPaidAndCheckIn(_Result r) async {
    try {
      await RegistrationController.instance.setPaid(r.regId, true);
      final error = await AttendanceController.instance.add(
        widget.eventId,
        r.name,
        regId: r.regId,
      );
      if (error != null) {
        if (!mounted) return;
        setState(
          () => _result = _Result(
            _Status.failed,
            name: r.name,
            regId: r.regId,
            message: error,
          ),
        );
        return;
      }
    } on Exception catch (error) {
      if (!mounted) return;
      setState(
        () => _result = _Result(
          _Status.failed,
          name: r.name,
          regId: r.regId,
          message: error.toString(),
        ),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _result = _Result(_Status.ok, name: r.name, regId: r.regId));
  }

  void _next() {
    setState(() {
      _result = null;
      _code.clear();
      _cooldown = DateTime.now().add(const Duration(milliseconds: 1200));
    });
  }

  Widget _manualCodeEntry({required bool cameraUnavailable}) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            cameraUnavailable
                ? Icons.no_photography_outlined
                : Icons.qr_code_scanner,
            size: 64,
            color: Colors.white54,
          ),
          const SizedBox(height: 12),
          Text(
            cameraUnavailable
                ? 'Camera access is unavailable. Paste the ticket code instead (use "Copy code" on the ticket).'
                : 'Camera scanning is not available on this device. Paste the ticket code instead (use "Copy code" on the ticket).',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _code,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Ticket code',
              hintStyle: TextStyle(color: Colors.white38),
              fillColor: Color(0x22FFFFFF),
            ),
            onSubmitted: (value) => _process(value.trim()),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _process(_code.text.trim()),
            child: const Text('Check in'),
          ),
        ],
      ),
    ),
  );

  Widget _resultCard(_Result r) {
    late Color color;
    late IconData icon;
    late String title;
    String sub = '';
    switch (r.status) {
      case _Status.ok:
        color = AppColors.green600;
        icon = Icons.check_circle;
        title = r.name;
        sub = 'Checked in';
        break;
      case _Status.already:
        color = const Color(0xFFB26A00);
        icon = Icons.info;
        title = r.name;
        sub = 'Already checked in';
        break;
      case _Status.unpaid:
        color = const Color(0xFFB26A00);
        icon = Icons.payments_outlined;
        title = r.name;
        sub = 'Registration fee not paid yet';
        break;
      case _Status.wrongEvent:
        color = const Color(0xFFC62828);
        icon = Icons.error;
        title = 'Wrong event';
        sub = 'This ticket is for a different event.';
        break;
      case _Status.invalid:
        color = const Color(0xFFC62828);
        icon = Icons.error;
        title = 'Unknown QR code';
        sub = 'This is not a YFC RiseHub ticket.';
        break;
      case _Status.failed:
        color = const Color(0xFFC62828);
        icon = Icons.error;
        title = 'Check-in failed';
        sub = r.message;
        break;
    }
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 44),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(sub, style: TextStyle(color: AppColors.green800, fontSize: 15)),
          const SizedBox(height: 14),
          if (r.status == _Status.unpaid) ...[
            FilledButton(
              onPressed: () => _markPaidAndCheckIn(r),
              child: const Text('Received payment · check in'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _next, child: const Text('Skip')),
          ] else
            FilledButton(onPressed: _next, child: const Text('Scan next')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = EventController.instance.byId(widget.eventId);
    return Scaffold(
      backgroundColor: Colors.black,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: OutlinedButton.icon(
            onPressed: _openManualAttendance,
            icon: const Icon(Icons.edit_note),
            label: const Text('Manual take attendance'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white70),
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ),
      ),
      appBar: AppBar(
        title: const Text('Scan QR code'),
        actions: [
          if (_cameraSupported) ...[
            IconButton(
              icon: const Icon(Icons.flashlight_on_outlined),
              tooltip: 'Flashlight',
              onPressed: () => _camera.toggleTorch(),
            ),
            IconButton(
              icon: const Icon(Icons.cameraswitch_outlined),
              tooltip: 'Switch camera',
              onPressed: () => _camera.switchCamera(),
            ),
          ],
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_cameraSupported) ...[
            MobileScanner(
              controller: _camera,
              onDetect: _onDetect,
              errorBuilder: (context, error) =>
                  _manualCodeEntry(cameraUnavailable: true),
            ),
          ] else
            _manualCodeEntry(cameraUnavailable: false),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: ListenableBuilder(
              listenable: AttendanceController.instance,
              builder: (context, _) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xB3000000),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e?.name ?? 'Event',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${AttendanceController.instance.countFor(widget.eventId)} in',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_result == null && _cameraSupported)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: Text(
                'Point the camera at the participant\'s QR code',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          if (_result != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: _resultCard(_result!),
            ),
        ],
      ),
    );
  }
}
