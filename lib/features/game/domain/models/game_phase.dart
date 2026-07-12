/// The game's finite set of phases. All flow decisions key off this enum
/// rather than scattered booleans.
enum GamePhase {
  idle,
  setup,
  revealingRoles,
  briefingComplete,
  playing,
  paused,
  voting,
  spyGuessing,
  result,
}
