/// MODEL: plain data only, no UI and no logic.
String _s(Map<String, dynamic> j, String k, [String d = '']) =>
    (j[k] as String?) ?? d;

class UserModel {
  final String id; // never changes, even if the email is edited
  final String username; // login name. New accounts: same as the email
  final String passwordHash;
  final String passwordSalt; // empty = account made before salting was added
  final String firstName;
  final String lastName;
  final String email;
  final String fullName; // "firstName lastName" (kept for older screens)
  final String gender;
  final String civilStatus; // no longer asked, kept so old data still loads
  final String birthdate;
  final String avatar;

  const UserModel({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.passwordSalt,
    required this.fullName,
    required this.gender,
    required this.birthdate,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.civilStatus = '',
    this.avatar = 'avatar1',
  });

  UserModel copyWith({
    String? username,
    String? passwordHash,
    String? passwordSalt,
    String? firstName,
    String? lastName,
    String? email,
    String? fullName,
    String? gender,
    String? civilStatus,
    String? birthdate,
    String? avatar,
  }) =>
      UserModel(
        id: id,
        username: username ?? this.username,
        passwordHash: passwordHash ?? this.passwordHash,
        passwordSalt: passwordSalt ?? this.passwordSalt,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        email: email ?? this.email,
        fullName: fullName ?? this.fullName,
        gender: gender ?? this.gender,
        civilStatus: civilStatus ?? this.civilStatus,
        birthdate: birthdate ?? this.birthdate,
        avatar: avatar ?? this.avatar,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'fullName': fullName,
        'gender': gender,
        'civilStatus': civilStatus,
        'birthdate': birthdate,
        'avatar': avatar,
      };

  /// Tolerant: accounts saved by older versions still load.
  /// Old accounts only had a full name, so it is split into first / last.
  factory UserModel.fromJson(Map<String, dynamic> j) {
    final full = _s(j, 'fullName');
    final parts = full.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final first = _s(j, 'firstName', parts.isEmpty ? '' : parts.first);
    final last = _s(j, 'lastName', parts.length > 1 ? parts.sublist(1).join(' ') : '');
    return UserModel(
      id: (j['id'] as String?) ?? (j['username'] as String),
      username: j['username'] as String,
      passwordHash: j['passwordHash'] as String,
      passwordSalt: _s(j, 'passwordSalt'),
      firstName: first,
      lastName: last,
      email: _s(j, 'email'),
      fullName: full.isEmpty ? '$first $last'.trim() : full,
      gender: _s(j, 'gender'),
      civilStatus: _s(j, 'civilStatus'),
      birthdate: _s(j, 'birthdate'),
      avatar: _s(j, 'avatar', 'avatar1'),
    );
  }
}
