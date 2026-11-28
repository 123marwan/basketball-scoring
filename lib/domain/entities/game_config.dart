const int kRegulationPeriods = 4;

class GameConfig {
  final String nameA;
  final String nameB;
  final int quarterMinutes;
  final int overtimeMinutes;
  final int timeoutsPerTeam;

  const GameConfig({
    required this.nameA,
    required this.nameB,
    this.quarterMinutes = 10,
    this.overtimeMinutes = 5,
    this.timeoutsPerTeam = 5,
  });
}