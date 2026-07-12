import 'package:flutter/foundation.dart';

/// A secret location in a location pack, with the roles it offers.
/// Every location must provide at least seven roles (verified by tests).
@immutable
class GameLocation {
  const GameLocation({
    required this.id,
    required this.locationName,
    required this.shortFlavorText,
    required this.roles,
  });

  final String id;
  final String locationName;
  final String shortFlavorText;
  final List<String> roles;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is GameLocation && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A named collection of locations that a round draws from.
@immutable
class LocationPack {
  const LocationPack({
    required this.id,
    required this.name,
    required this.description,
    required this.locations,
  });

  final String id;
  final String name;
  final String description;
  final List<GameLocation> locations;
}
