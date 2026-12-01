/// MODEL: one event. Plain data only.
class EventModel {
  final String id;
  final String owner; // id of the account that owns this event
  final String name;
  final DateTime startsAt; // date and time together
  final String venue;
  final String description;
  final double regFee; // 0 = free
  final DateTime createdAt;

  const EventModel({
    required this.id,
    required this.owner,
    required this.name,
    required this.startsAt,
    required this.createdAt,
    this.venue = '',
    this.description = '',
    this.regFee = 0,
  });

  EventModel copyWith({
    String? name,
    DateTime? startsAt,
    String? venue,
    String? description,
    double? regFee,
  }) =>
      EventModel(
        id: id,
        owner: owner,
        name: name ?? this.name,
        startsAt: startsAt ?? this.startsAt,
        venue: venue ?? this.venue,
        description: description ?? this.description,
        regFee: regFee ?? this.regFee,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'owner': owner,
        'name': name,
        'startsAt': startsAt.toIso8601String(),
        'venue': venue,
        'description': description,
        'regFee': regFee,
        'createdAt': createdAt.toIso8601String(),
      };

  factory EventModel.fromJson(Map<String, dynamic> j) => EventModel(
        id: j['id'] as String,
        owner: j['owner'] as String,
        name: j['name'] as String,
        startsAt: DateTime.parse(j['startsAt'] as String),
        venue: (j['venue'] as String?) ?? '',
        description: (j['description'] as String?) ?? '',
        regFee: (j['regFee'] as num?)?.toDouble() ?? 0,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
