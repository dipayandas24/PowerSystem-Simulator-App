class ContingencyResult {
  final bool converged;

  final String outagedComponent;

  final List<String> disconnectedComponents;

  final List<double> voltages;
  final List<double> angles;

  final double pLoss;
  final double qLoss;

  final double maxVoltageDeviation;

  final String? errorMessage;

  const ContingencyResult({
    required this.converged,
    required this.outagedComponent,
    required this.disconnectedComponents,
    required this.voltages,
    required this.angles,
    required this.pLoss,
    required this.qLoss,
    required this.maxVoltageDeviation,
    this.errorMessage,
  });
}