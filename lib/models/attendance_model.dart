/// MODEL: one person who attended one event.
class AttendanceModel {
  final String id;
  final String owner; // id of the account that recorded it
  final String eventId;
  final String name;
  final String regId; // not empty = checked in by scanning a QR ticket
  final DateTime checkedInAt;

  const AttendanceModel({
    required this.id,
    required this.owner,
    required this.eventId,
    required this.name,
    required this.checkedInAt,
    this.regId = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'owner': owner,
        'eventId': eventId,
        'name': name,
        'regId': regId,
        'checkedInAt': checkedInAt.toIso8601String(),
      };

  factory AttendanceModel.fromJson(Map<String, dynamic> j) => AttendanceModel(
        id: j['id'] as String,
        owner: j['owner'] as String,
        eventId: j['eventId'] as String,
        name: j['name'] as String,
        regId: (j['regId'] as String?) ?? '',
        checkedInAt: DateTime.parse(j['checkedInAt'] as String),
      );
}
