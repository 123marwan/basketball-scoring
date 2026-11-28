import 'player.dart';

class TeamRoster {
  final List<Player> players; // 12
  final List<String> activeIds; // 5

  const TeamRoster({required this.players, required this.activeIds});

  factory TeamRoster.defaults(String teamPrefix) {
    final players = List.generate(12, (i) => Player(id: '${teamPrefix}_p${i + 1}', name: 'لاعب ${i + 1}'));
    return TeamRoster(players: players, activeIds: players.take(5).map((p) => p.id).toList());
  }

  TeamRoster copyWith({List<Player>? players, List<String>? activeIds}) => TeamRoster(
        players: players ?? this.players,
        activeIds: activeIds ?? this.activeIds,
      );

  List<Player> get activePlayers => activeIds.map((id) => players.firstWhere((p) => p.id == id)).toList();
  List<Player> get benchPlayers => players.where((p) => !activeIds.contains(p.id)).toList();
}