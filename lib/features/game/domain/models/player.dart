import 'package:flutter/foundation.dart';

/// A player in the current round. [role] is null for the Spy.
@immutable
class Player {
  const Player({
    required this.name,
    this.isSpy = false,
    this.role,
  });

  final String name;
  final bool isSpy;
  final String? role;

  Player copyWith({String? name, bool? isSpy, String? Function()? role}) {
    return Player(
      name: name ?? this.name,
      isSpy: isSpy ?? this.isSpy,
      role: role != null ? role() : this.role,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player &&
          other.name == name &&
          other.isSpy == isSpy &&
          other.role == role;

  @override
  int get hashCode => Object.hash(name, isSpy, role);
}
