import 'package:flutter_test/flutter_test.dart';
import 'package:basketball/domain/entities/game_config.dart';
import 'package:basketball/domain/enums/game_status.dart';
import 'package:basketball/domain/usecases/game_engine.dart';

void main() {
  GameEngine makeEngine({int quarterMinutes = 10, int overtimeMinutes = 5}) {
    return GameEngine(GameConfig(
      nameA: 'A', nameB: 'B', quarterMinutes: quarterMinutes, overtimeMinutes: overtimeMinutes, timeoutsPerTeam: 5,
    ));
  }

  group('GameEngine - scoring/fouls/timer/flow', () {
    test('بعد Q4 والنتيجة تعادل → فترة OT، وlast OT تعادل → OT2', () {
      final e = makeEngine(overtimeMinutes: 5);
      for (int i = 0; i < 3; i++) { e.endPeriod(); }
      expect(e.state.current, 3);
      e.addPoints(0, 10); e.addPoints(1, 10);
      e.endPeriod();
      expect(e.state.isOvertime, true);
      expect(e.state.current, 4);
      expect(e.state.periodLabel, 'كورتر إضافي');
      expect(e.state.remainingMs, 5 * 60 * 1000);
      expect(e.state.status, GameStatus.ready);
      e.addPoints(0, 2); e.addPoints(1, 2);
      e.endPeriod();
      expect(e.state.current, 5);
      expect(e.state.periodLabel, 'كورتر إضافي 2');
    });

    test('بعد Q4 والفارق نقطة → status = finished وresult صحيح', () {
      final e = makeEngine();
      for (int i = 0; i < 3; i++) { e.endPeriod(); }
      e.addPoints(0, 50); e.addPoints(1, 49);
      e.endPeriod();
      expect(e.state.status, GameStatus.finished);
      final r = e.state.result;
      expect(r, isNotNull);
      expect(r!.winnerIndex, 0);
      expect(r.loserIndex, 1);
      expect(r.totals, [50, 49]);
      expect(r.margin, 1);
      expect(r.overtimeCount, 0);
    });

    test('الفاولات توصل 5 → isBonus، ويبدأ الكورتر الجديد من صفر', () {
      final e = makeEngine();
      for (int i = 0; i < 5; i++) { e.adjustFouls(0, 1); }
      expect(e.state.teamFouls(0), 5);
      expect(e.state.isBonus(0), true);
      e.endPeriod();
      expect(e.state.current, 1);
      expect(e.state.teamFouls(0), 0);
      expect(e.state.isBonus(0), false);
    });

    test('−1 على فريق سكوره صفر في الفترة → يفضل صفر', () {
      final e = makeEngine();
      e.addPoints(0, -1);
      expect(e.state.totals[0], 0);
      expect(e.state.periods[e.state.current].a, 0);
      e.addPoints(0, 3);
      e.addPoints(0, -1);
      expect(e.state.periods[e.state.current].a, 2);
    });

    test('استخدام تايم أوت يطلب إيقاف الساعة لو كانت شغالة وإرجاعه لا يشغلها', () {
      final e = makeEngine();
      e.setRunning();
      expect(e.state.status, GameStatus.running);
      final shouldPause = e.toggleTimeout(0, 0);
      expect(shouldPause, true);
      expect(e.state.status, GameStatus.paused);
      expect(e.state.timeoutsUsed[0][0], true);
      final shouldPause2 = e.toggleTimeout(0, 0);
      expect(shouldPause2, false);
      expect(e.state.timeoutsUsed[0][0], false);
      expect(e.state.status, GameStatus.paused);
    });

    test('tick بعد انتهاء الوقت يضبط timeUp ولا يسمح بالتشغيل عبر setRunning', () {
      final e = makeEngine();
      e.tick(0);
      expect(e.state.status, GameStatus.timeUp);
      e.setRunning();
      expect(e.state.status, GameStatus.timeUp);
    });

    test('resetPeriod يصفّر الفترة الحالية فقط، وresetGame يرجّع كل حاجة', () {
      final e = makeEngine();
      e.addPoints(0, 5); e.adjustFouls(0, 2);
      e.endPeriod();
      e.addPoints(0, 3); e.addPoints(1, 4); e.adjustFouls(1, 1); e.toggleTimeout(1, 0);
      e.resetPeriod();
      expect(e.state.current, 1);
      expect(e.state.periods[1].a, 0);
      expect(e.state.periods[1].b, 0);
      expect(e.state.periods[1].foulsB, 0);
      expect(e.state.totals[0], 5);
      expect(e.state.status, GameStatus.ready);
      expect(e.state.timeoutsUsed[1][0], true);
      e.resetGame();
      expect(e.state.current, 0);
      expect(e.state.periods.length, 1);
      expect(e.state.totals, [0, 0]);
      expect(e.state.timeoutsUsed[1][0], false);
      expect(e.state.status, GameStatus.ready);
    });

    test('undo يتراجع عن آخر إجراء', () {
      final e = makeEngine();
      e.addPoints(0, 2);
      expect(e.state.totals[0], 2);
      expect(e.canUndo, true);
      e.undo();
      expect(e.state.totals[0], 0);
    });
  });
}