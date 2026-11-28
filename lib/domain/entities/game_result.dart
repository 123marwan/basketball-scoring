import 'period_score.dart';

class GameResult {
  final int winnerIndex;
  final int loserIndex;
  final List<int> totals;
  final int margin;
  final int overtimeCount;
  final List<PeriodScore> periods;

  const GameResult({
    required this.winnerIndex,
    required this.loserIndex,
    required this.totals,
    required this.margin,
    required this.overtimeCount,
    required this.periods,
  });
}