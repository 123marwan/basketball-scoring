import 'package:flutter_test/flutter_test.dart';
import 'package:basketball/domain/entities/game_config.dart';
import 'package:basketball/domain/enums/game_status.dart';
import 'package:basketball/presentation/controllers/game_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  GameController makeController() => GameController(const GameConfig(nameA: 'A', nameB: 'B', quarterMinutes: 10, overtimeMinutes: 5, timeoutsPerTeam: 5));

  test('GameController undo يستعيد الحالة السابقة', () {
    final c = makeController();
    c.addPoints(0, 3);
    expect(c.state.totals[0], 3);
    c.undo();
    expect(c.state.totals[0], 0);
    c.dispose();
  });

  test('GameController toggleTimeout أثناء التشغيل يوقف الساعة', () {
    final c = makeController();
    c.start();
    expect(c.state.status, GameStatus.running);
    c.toggleTimeout(0, 0);
    expect(c.state.status, GameStatus.paused);
    expect(c.state.timeoutsUsed[0][0], true);
    c.dispose();
  });
}