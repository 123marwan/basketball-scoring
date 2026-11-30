import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../domain/entities/game_config.dart';
import '../../domain/entities/game_result.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/enums/game_status.dart';
import '../../domain/usecases/game_engine.dart';

void _wakelockEnable() {
  try { WakelockPlus.enable().catchError((_) {}); } catch (_) {}
}
void _wakelockDisable() {
  try { WakelockPlus.disable().catchError((_) {}); } catch (_) {}
}

class GameController extends ChangeNotifier {
  final GameEngine _engine;
  Timer? _ticker;
  DateTime? _endAt;
  DateTime? _shotEndAt;
  int _lastShownSecond = -1;
  int _lastShotSecond = -1;

  GameController(GameConfig config) : _engine = GameEngine(config) {
    _lastShownSecond = (state.remainingMs / 1000).ceil();
    _lastShotSecond = (state.shotClockMs / 1000).ceil();
  }

  GameState get state => _engine.state;
  bool get canUndo => _engine.canUndo;
  GameResult? get result => state.result;

  void toggleClock() {
    final s = state.status;
    if (s == GameStatus.ready || s == GameStatus.paused) {
      start();
    } else if (s == GameStatus.running) {
      pause();
    }
  }

  void start() {
    final s = state.status;
    if (s == GameStatus.running || s == GameStatus.timeUp || s == GameStatus.finished) return;
    _endAt = DateTime.now().add(Duration(milliseconds: state.remainingMs));
    _shotEndAt = DateTime.now().add(Duration(milliseconds: state.shotClockMs));
    _engine.setRunning();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
    _wakelockEnable();
    notifyListeners();
  }

  void pause() {
    if (state.status != GameStatus.running) return;
    _ticker?.cancel();
    _ticker = null;
    int remaining = state.remainingMs;
    int shotRemaining = state.shotClockMs;
    if (_endAt != null) {
      remaining = _endAt!.difference(DateTime.now()).inMilliseconds;
      if (remaining < 0) remaining = 0;
    }
    if (_shotEndAt != null) {
      shotRemaining = _shotEndAt!.difference(DateTime.now()).inMilliseconds;
      if (shotRemaining < 0) shotRemaining = 0;
    }
    _shotEndAt = null;
    _endAt = null;
    _engine.setPaused(remaining);
    _engine.tick(remaining, shotClockMs: shotRemaining);
    _wakelockDisable();
    notifyListeners();
  }

  void _tick() {
    if (_endAt == null) return;
    final now = DateTime.now();
    final ms = _endAt!.difference(now).inMilliseconds;
    int shotMs = state.shotClockMs;
    if (_shotEndAt != null) {
      shotMs = _shotEndAt!.difference(now).inMilliseconds;
      if (shotMs < 0) shotMs = 0;
    }
    if (ms <= 0) {
      _ticker?.cancel();
      _ticker = null;
      _endAt = null;
      _shotEndAt = null;
      _engine.tick(0, shotClockMs: shotMs);
      HapticFeedback.heavyImpact();
      _wakelockDisable();
      _lastShownSecond = 0;
      _lastShotSecond = (shotMs / 1000).ceil();
      notifyListeners();
      return;
    }
    final sec = (ms / 1000).ceil();
    final shotSec = (shotMs / 1000).ceil();
    _engine.tick(ms, shotClockMs: shotMs);
    if (sec != _lastShownSecond || shotSec != _lastShotSecond) {
      _lastShownSecond = sec;
      _lastShotSecond = shotSec;
      notifyListeners();
    }
  }

  void addPoints(int team, int n, {String? playerId}) {
    if (state.status == GameStatus.finished) return;
    _engine.addPoints(team, n, playerId: playerId);
    _syncShotClockAfterChange(reset: true);
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void selectPeriod(int index) {
    if (index < 0 || index >= state.periods.length) return;
    if (index == state.current) return;
    if (state.status == GameStatus.running) _pauseTimersOnly();
    _engine.selectPeriod(index);
    notifyListeners();
  }

  void setScore(int team, int newScore) {
    if (state.status == GameStatus.finished) return;
    _engine.setScore(team, newScore);
    _syncShotClockAfterChange(reset: true);
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void _syncShotClockAfterChange({bool reset = false}) {
    if (state.status == GameStatus.running) {
      _shotEndAt = DateTime.now().add(Duration(milliseconds: state.shotClockMs));
      _lastShotSecond = (state.shotClockMs / 1000).ceil();
    } else {
      _shotEndAt = null;
      _lastShotSecond = (state.shotClockMs / 1000).ceil();
    }
  }

  void resetShotClock([int ms = 24000]) {
    _engine.resetShotClock(ms);
    if (state.status == GameStatus.running) {
      _shotEndAt = DateTime.now().add(Duration(milliseconds: state.shotClockMs));
    }
    _lastShotSecond = (state.shotClockMs / 1000).ceil();
    notifyListeners();
  }

  void commitPlayerFoul(int team, String playerId, {int delta = 1}) {
    if (state.status == GameStatus.finished) return;
    final wasRunning = state.status == GameStatus.running;
    final shouldPause = _engine.commitPlayerFoul(team, playerId, delta: delta);
    if (shouldPause && wasRunning) {
      _pauseTimersOnly();
    }
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void substitutePlayer(int team, String outId, String inId) {
    _engine.substitutePlayer(team, outId, inId);
    notifyListeners();
  }

  void renamePlayer(int team, String playerId, String newName) {
    _engine.renamePlayer(team, playerId, newName);
    notifyListeners();
  }

  void _pauseTimersOnly() {
    _ticker?.cancel();
    _ticker = null;
    int remaining = state.remainingMs;
    int shotRemaining = state.shotClockMs;
    if (_endAt != null) remaining = _endAt!.difference(DateTime.now()).inMilliseconds.clamp(0, 1 << 30);
    if (_shotEndAt != null) shotRemaining = _shotEndAt!.difference(DateTime.now()).inMilliseconds.clamp(0, 24000);
    _endAt = null; _shotEndAt = null;
    _engine.setPaused(remaining);
    _engine.tick(remaining, shotClockMs: shotRemaining);
    _wakelockDisable();
  }

  void adjustFouls(int team, int delta) {
    if (state.status == GameStatus.finished) return;
    _engine.adjustFouls(team, delta);
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void toggleTimeout(int team, int index) {
    if (state.status == GameStatus.finished) return;
    final wasRunning = state.status == GameStatus.running;
    final shouldPause = _engine.toggleTimeout(team, index);
    if (shouldPause && wasRunning) {
      _pauseTimersOnly();
    }
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void rename(int team, String value) {
    _engine.rename(team, value);
    notifyListeners();
  }

  void endPeriod() {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
    _shotEndAt = null;
    _wakelockDisable();
    _engine.endPeriod();
    _lastShownSecond = (state.remainingMs / 1000).ceil();
    _lastShotSecond = (state.shotClockMs / 1000).ceil();
    notifyListeners();
  }

  void resetPeriod() {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
    _shotEndAt = null;
    _wakelockDisable();
    _engine.resetPeriod();
    _lastShownSecond = (state.remainingMs / 1000).ceil();
    _lastShotSecond = (state.shotClockMs / 1000).ceil();
    notifyListeners();
  }

  void resetGame() {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
    _shotEndAt = null;
    _wakelockDisable();
    _engine.resetGame();
    _lastShownSecond = (state.remainingMs / 1000).ceil();
    _lastShotSecond = (state.shotClockMs / 1000).ceil();
    notifyListeners();
  }

  void undo() {
    if (!_engine.canUndo) return;
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
    _shotEndAt = null;
    _engine.undo();
    _wakelockDisable();
    _lastShownSecond = (state.remainingMs / 1000).ceil();
    _lastShotSecond = (state.shotClockMs / 1000).ceil();
    if (state.status == GameStatus.running) {
      _engine.setPaused(state.remainingMs);
    }
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    _endAt = null;
    _shotEndAt = null;
    _wakelockDisable();
    super.dispose();
  }
}