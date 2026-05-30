class Branch {
  final int fromBus;
  final int toBus;

  final double resistance;
  final double reactance;
  final double admittance;

  const Branch({
    required this.fromBus,
    required this.toBus,
    required this.resistance,
    required this.reactance,
    required this.admittance,
  });

  @override
  String toString() {
    return '''
Branch(
  from: $fromBus,
  to: $toBus,
  R: $resistance,
  X: $reactance,
  B: $admittance
)
''';
  }
}