class Bus {
  final int id;
  final String name;

  final double voltage;
  final double angle;

  final double p;
  final double q;

  final bool isSlack;
  final bool isPV;
  final bool isPQ;

  const Bus({
    required this.id,
    required this.name,
    required this.voltage,
    required this.angle,
    required this.p,
    required this.q,
    required this.isSlack,
    required this.isPV,
    required this.isPQ,
  });

  @override
  String toString() {
    return '''
Bus(
  id: $id,
  V: $voltage,
  θ: $angle,
  P: $p,
  Q: $q,
  slack: $isSlack,
  pv: $isPV,
  pq: $isPQ
)
''';
  }
}