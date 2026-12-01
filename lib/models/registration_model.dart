/// MODEL: one person registered for one event (this is what the QR ticket
/// points to). Plain data only.
class RegistrationModel {
  final String id;
  final String eventId;
  final String userId; // the member who registered
  final String name; // shown to the organizer when the QR is scanned
  final bool paid; // true when the event is free or the fee was received
  final DateTime registeredAt;

  const RegistrationModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.name,
    required this.paid,
    required this.registeredAt,
  });

  RegistrationModel copyWith({bool? paid, String? name}) => RegistrationModel(
        id: id,
        eventId: eventId,
        userId: userId,
        name: name ?? this.name,
        paid: paid ?? this.paid,
        registeredAt: registeredAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'userId': userId,
        'name': name,
        'paid': paid,
        'registeredAt': registeredAt.toIso8601String(),
      };

  factory RegistrationModel.fromJson(Map<String, dynamic> j) => RegistrationModel(
        id: j['id'] as String,
        eventId: j['eventId'] as String,
        userId: j['userId'] as String,
        name: j['name'] as String,
        paid: (j['paid'] as bool?) ?? false,
        registeredAt: DateTime.parse(j['registeredAt'] as String),
      );
}
