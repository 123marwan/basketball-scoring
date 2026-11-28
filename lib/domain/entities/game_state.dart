import '../enums/game_status.dart';
import 'game_config.dart';
import 'game_result.dart';
import 'period_score.dart';
import 'team_roster.dart';

class GameState {
  final GameConfig config;
  final List<PeriodScore> periods;
  final int current;
  final GameStatus status;
  final int remainingMs;
  final int shotClockMs;
  final List<List<bool>> timeoutsUsed;
  final String nameA;
  final String nameB;
  final GameResult? result;
  final List<TeamRoster> rosters; // [A, B]

  const GameState({
    required this.config,
    required this.periods,
    required this.current,
    required this.status,
    required this.remainingMs,
    required this.shotClockMs,
    required this.timeoutsUsed,
    required this.nameA,
    required this.nameB,
    required this.result,
    required this.rosters,
  });

  factory GameState.initial(GameConfig config) => GameState(
        config: config,
        periods: const [PeriodScore()],
        current: 0,
        status: GameStatus.ready,
        remainingMs: config.quarterMinutes * 60 * 1000,
        shotClockMs: 24000,
        timeoutsUsed: [
          List<bool>.filled(config.timeoutsPerTeam, false),
          List<bool>.filled(config.timeoutsPerTeam, false),
        ],
        nameA: config.nameA,
        nameB: config.nameB,
        result: null,
        rosters: [TeamRoster.defaults('A'), TeamRoster.defaults('B')],
      );

  bool get isOvertime => current >= kRegulationPeriods;
  int get periodDurationMs =>
      (isOvertime ? config.overtimeMinutes : config.quarterMinutes) * 60 * 1000;

  String get periodLabel {
    if (current < kRegulationPeriods) return 'الكورتر ${current + 1}';
    final ot = current - kRegulationPeriods + 1;
    return ot == 1 ? 'كورتر إضافي' : 'كورتر إضافي $ot';
  }

  String get periodShortLabel {
    if (current < kRegulationPeriods) return 'Q${current + 1}';
    final ot = current - kRegulationPeriods + 1;
    return ot == 1 ? 'OT' : 'OT$ot';
  }

  List<int> get totals {
    int a = 0, b = 0;
    for (final p in periods) {
      a += p.a;
      b += p.b;
    }
    return [a, b];
  }

  int teamFouls(int team) => team == 0 ? periods[current].foulsA : periods[current].foulsB;
  bool isBonus(int team) => teamFouls(team) >= 5;
  bool get isFinal => current >= kRegulationPeriods - 1;
  bool get canScore => status != GameStatus.finished;

  GameState copyWith({
    List<PeriodScore>? periods,
    int? current,
    GameStatus? status,
    int? remainingMs,
    int? shotClockMs,
    List<List<bool>>? timeoutsUsed,
    String? nameA,
    String? nameB,
    GameResult? result,
    List<TeamRoster>? rosters,
    bool clearResult = false,
  }) {
    return GameState(
      config: config,
      periods: periods ?? this.periods,
      current: current ?? this.current,
      status: status ?? this.status,
      remainingMs: remainingMs ?? this.remainingMs,
      shotClockMs: shotClockMs ?? this.shotClockMs,
      timeoutsUsed: timeoutsUsed ?? this.timeoutsUsed,
      nameA: nameA ?? this.nameA,
      nameB: nameB ?? this.nameB,
      result: clearResult ? null : (result ?? this.result),
      rosters: rosters ?? this.rosters,
    );
  }

  GameState deepCopy() => GameState(
        config: config,
        periods: periods.map((p) => p.copyWith()).toList(),
        current: current,
        status: status,
        remainingMs: remainingMs,
        shotClockMs: shotClockMs,
        timeoutsUsed: timeoutsUsed.map((l) => List<bool>.from(l)).toList(),
        nameA: nameA,
        nameB: nameB,
        result: result,
        rosters: rosters.map((r) => r.copyWith(players: r.players.map((p) => p.copyWith()).toList(), activeIds: List<String>.from(r.activeIds))).toList(),
      );
}