class LoadFlowResult {
  final List<double> voltage;
  final List<double> angle;

  final int iterations;
  final bool converged;

  final double pSlack;
  final double qSlack;

  final double pLoss;
  final double qLoss;

  final List<double> pInjection;
  final List<double> qInjection;

  const LoadFlowResult({
    required this.voltage,
    required this.angle,
    required this.iterations,
    required this.converged,
    required this.pSlack,
    required this.qSlack,
    required this.pLoss,
    required this.qLoss,
    required this.pInjection,
    required this.qInjection,
  });
}