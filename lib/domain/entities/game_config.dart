const int kRegulationPeriods = 4;

enum ScoreInputMode { scroll, buttons }

class GameConfig {
  final String nameA;
  final String nameB;
  final int quarterMinutes;
  final int overtimeMinutes;
  final int timeoutsPerTeam;
  final ScoreInputMode scoreInputMode;

  const GameConfig({
    required this.nameA,
    required this.nameB,
    this.quarterMinutes = 10,
    this.overtimeMinutes = 5,
    this.timeoutsPerTeam = 5,
    this.scoreInputMode = ScoreInputMode.scroll,
  });
}