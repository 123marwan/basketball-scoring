class PeriodScore {
  final int a;
  final int b;
  final int foulsA;
  final int foulsB;

  const PeriodScore({this.a = 0, this.b = 0, this.foulsA = 0, this.foulsB = 0});

  PeriodScore copyWith({int? a, int? b, int? foulsA, int? foulsB}) => PeriodScore(
        a: a ?? this.a,
        b: b ?? this.b,
        foulsA: foulsA ?? this.foulsA,
        foulsB: foulsB ?? this.foulsB,
      );
}