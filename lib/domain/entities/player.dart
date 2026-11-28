class Player {
  final String id;
  final String name;
  final int fouls;
  final int points;

  const Player({required this.id, required this.name, this.fouls = 0, this.points = 0});

  Player copyWith({String? id, String? name, int? fouls, int? points}) => Player(
        id: id ?? this.id,
        name: name ?? this.name,
        fouls: fouls ?? this.fouls,
        points: points ?? this.points,
      );
}