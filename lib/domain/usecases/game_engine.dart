import '../../core/constants/app_strings.dart';
import '../entities/game_config.dart';
import '../entities/game_result.dart';
import '../entities/game_state.dart';
import '../entities/period_score.dart';
import '../entities/team_roster.dart';
import '../enums/game_status.dart';

class GameEngine {
  GameState state;
  final List<GameState> _history = [];

  GameEngine(GameConfig config) : state = GameState.initial(config);

  bool get canUndo => _history.isNotEmpty;

  void _pushHistory() {
    _history.add(state.deepCopy());
    if (_history.length > 100) _history.removeAt(0);
  }

  void undo() {
    if (_history.isEmpty) return;
    state = _history.removeLast();
  }

  void addPoints(int team, int n, {String? playerId}) {
    if (state.status == GameStatus.finished) return;
    _pushHistory();
    final periods = state.periods.map((p) => p.copyWith()).toList();
    final p = periods[state.current];
    if (team == 0) {
      periods[state.current] = p.copyWith(a: (p.a + n).clamp(0, 1 << 30));
    } else {
      periods[state.current] = p.copyWith(b: (p.b + n).clamp(0, 1 << 30));
    }
    var rosters = _copyRosters();
    if (playerId != null && n != 0) {
      rosters = _addPlayerPoints(rosters, team, playerId, n);
    }
    state = state.copyWith(periods: periods, rosters: rosters, shotClockMs: 24000);
  }

  void setScore(int team, int newScore) {
    if (state.status == GameStatus.finished) return;
    final currentTotal = state.totals[team];
    final delta = newScore - currentTotal;
    if (delta == 0) return;
    _pushHistory();
    final periods = state.periods.map((p) => p.copyWith()).toList();
    final p = periods[state.current];
    final periodVal = team == 0 ? p.a : p.b;
    final nextPeriodVal = (periodVal + delta).clamp(0, 1 << 30);
    periods[state.current] = team == 0 ? p.copyWith(a: nextPeriodVal) : p.copyWith(b: nextPeriodVal);
    state = state.copyWith(periods: periods, shotClockMs: 24000);
  }

  List<TeamRoster> _copyRosters() => state.rosters.map((r) => r.copyWith(players: r.players.map((p) => p.copyWith()).toList(), activeIds: List<String>.from(r.activeIds))).toList();

  List<TeamRoster> _addPlayerPoints(List<TeamRoster> rosters, int team, String playerId, int n) {
    final r = rosters[team];
    rosters[team] = r.copyWith(players: r.players.map((p) => p.id == playerId ? p.copyWith(points: (p.points + n).clamp(0, 1 << 30)) : p).toList());
    return rosters;
  }

  void adjustFouls(int team, int delta) {
    if (state.status == GameStatus.finished) return;
    _pushHistory();
    final periods = state.periods.map((p) => p.copyWith()).toList();
    final p = periods[state.current];
    if (team == 0) {
      periods[state.current] = p.copyWith(foulsA: (p.foulsA + delta).clamp(0, 1 << 30));
    } else {
      periods[state.current] = p.copyWith(foulsB: (p.foulsB + delta).clamp(0, 1 << 30));
    }
    state = state.copyWith(periods: periods);
  }

  /// Commit foul for a specific player. Returns whether clocks should pause.
  bool commitPlayerFoul(int team, String playerId, {int delta = 1}) {
    if (state.status == GameStatus.finished) return false;
    _pushHistory();
    final periods = state.periods.map((p) => p.copyWith()).toList();
    final p = periods[state.current];
    if (team == 0) {
      periods[state.current] = p.copyWith(foulsA: (p.foulsA + delta).clamp(0, 1 << 30));
    } else {
      periods[state.current] = p.copyWith(foulsB: (p.foulsB + delta).clamp(0, 1 << 30));
    }
    var rosters = _copyRosters();
    final r = rosters[team];
    rosters[team] = r.copyWith(players: r.players.map((pl) => pl.id == playerId ? pl.copyWith(fouls: (pl.fouls + delta).clamp(0, 1 << 30)) : pl).toList());
    final shouldPause = state.status == GameStatus.running && delta > 0;
    state = state.copyWith(periods: periods, rosters: rosters, status: shouldPause ? GameStatus.paused : state.status);
    return shouldPause;
  }

  void substitutePlayer(int team, String outId, String inId) {
    if (state.status == GameStatus.finished) return;
    final r = state.rosters[team];
    if (!r.activeIds.contains(outId) || r.activeIds.contains(inId)) return;
    final inP = r.players.where((p) => p.id == inId).toList();
    if (inP.isEmpty) return;
    if (inP.first.fouls >= 5) return;
    _pushHistory();
    final rosters = _copyRosters();
    final active = List<String>.from(rosters[team].activeIds);
    final idx = active.indexOf(outId);
    if (idx < 0) return;
    active[idx] = inId;
    rosters[team] = rosters[team].copyWith(activeIds: active);
    state = state.copyWith(rosters: rosters);
  }

  void selectPeriod(int index) {
    if (index < 0 || index >= state.periods.length) return;
    if (index == state.current) return;
    _pushHistory();
    state = state.copyWith(current: index, status: state.status == GameStatus.running ? GameStatus.paused : state.status);
  }

  void renamePlayer(int team, String playerId, String newName) {
    final v = newName.trim();
    if (v.isEmpty) return;
    _pushHistory();
    final rosters = _copyRosters();
    final r = rosters[team];
    rosters[team] = r.copyWith(
      players: r.players.map((p) => p.id == playerId ? p.copyWith(name: v) : p).toList(),
    );
    state = state.copyWith(rosters: rosters);
  }

  void resetShotClock([int ms = 24000]) {
    state = state.copyWith(shotClockMs: ms.clamp(0, 24000));
  }

  /// Returns true if the action caused the clock to pause (caller should pause timer).
  bool toggleTimeout(int team, int index) {
    if (state.status == GameStatus.finished) return false;
    if (index < 0 || index >= state.timeoutsUsed[team].length) return false;
    _pushHistory();
    final timeouts = state.timeoutsUsed.map((l) => List<bool>.from(l)).toList();
    final used = timeouts[team][index];
    bool shouldPause = false;
    if (!used) {
      timeouts[team][index] = true;
      if (state.status == GameStatus.running) shouldPause = true;
    } else {
      timeouts[team][index] = false;
    }
    state = state.copyWith(
      timeoutsUsed: timeouts,
      status: shouldPause ? GameStatus.paused : state.status,
    );
    return shouldPause;
  }

  void rename(int team, String value) {
    final v = value.trim();
    final fallback = team == 0 ? AppStrings.teamA : AppStrings.teamB;
    final name = v.isEmpty ? fallback : v;
    if (team == 0) {
      if (state.nameA == name) return;
      _pushHistory();
      state = state.copyWith(nameA: name);
    } else {
      if (state.nameB == name) return;
      _pushHistory();
      state = state.copyWith(nameB: name);
    }
  }

  void setRunning() {
    if (state.status == GameStatus.running ||
        state.status == GameStatus.timeUp ||
        state.status == GameStatus.finished) return;
    state = state.copyWith(status: GameStatus.running);
  }

  void setPaused(int remainingMs) {
    if (state.status != GameStatus.running) return;
    state = state.copyWith(status: GameStatus.paused, remainingMs: remainingMs.clamp(0, 1 << 30));
  }

  void tick(int remainingMs, {int? shotClockMs}) {
    final nextShot = (shotClockMs ?? state.shotClockMs).clamp(0, 24000);
    if (remainingMs <= 0) {
      state = state.copyWith(remainingMs: 0, shotClockMs: nextShot, status: GameStatus.timeUp);
    } else {
      state = state.copyWith(remainingMs: remainingMs, shotClockMs: nextShot);
    }
  }

  void endPeriod() {
    if (state.status == GameStatus.finished) return;
    _pushHistory();
    final s = state;
    if (s.current < kRegulationPeriods - 1) {
      _startNextPeriod(from: s, overtime: false);
    } else {
      final t = s.totals;
      if (t[0] == t[1]) {
        _startNextPeriod(from: s, overtime: true);
      } else {
        _finish(from: s);
      }
    }
  }

  void _startNextPeriod({required GameState from, required bool overtime}) {
    final periods = from.periods.map((p) => p.copyWith()).toList()..add(const PeriodScore());
    final next = from.current + 1;
    final isOt = next >= kRegulationPeriods;
    final ms = (isOt ? from.config.overtimeMinutes : from.config.quarterMinutes) * 60 * 1000;
    state = from.copyWith(
      periods: periods,
      current: next,
      remainingMs: ms,
      shotClockMs: 24000,
      status: GameStatus.ready,
      clearResult: true,
    );
  }

  void _finish({required GameState from}) {
    final t = from.totals;
    final winner = t[0] >= t[1] ? 0 : 1;
    final loser = winner == 0 ? 1 : 0;
    final result = GameResult(
      winnerIndex: winner,
      loserIndex: loser,
      totals: List<int>.from(t),
      margin: (t[winner] - t[loser]).abs(),
      overtimeCount: from.current >= kRegulationPeriods ? from.current - kRegulationPeriods + 1 : 0,
      periods: from.periods.map((p) => p.copyWith()).toList(),
    );
    state = from.copyWith(status: GameStatus.finished, remainingMs: 0, result: result);
  }

  void resetPeriod() {
    _pushHistory();
    final isOt = state.current >= kRegulationPeriods;
    final ms = (isOt ? state.config.overtimeMinutes : state.config.quarterMinutes) * 60 * 1000;
    final periods = state.periods.map((p) => p.copyWith()).toList();
    periods[state.current] = const PeriodScore();
    state = state.copyWith(periods: periods, remainingMs: ms, shotClockMs: 24000, status: GameStatus.ready);
  }

  void resetGame() {
    _pushHistory();
    state = GameState.initial(state.config).copyWith(nameA: state.nameA, nameB: state.nameB);
  }
}