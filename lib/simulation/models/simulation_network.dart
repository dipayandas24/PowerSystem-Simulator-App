class SimulationNetwork {
  final int busCount;

  final List<double> voltage;
  final List<double> theta;

  final List<double> activePower;
  final List<double> reactivePower;

  final List<int> slackBuses;
  final List<int> pvBuses;
  final List<int> pqBuses;

  const SimulationNetwork({
    required this.busCount,
    required this.voltage,
    required this.theta,
    required this.activePower,
    required this.reactivePower,
    required this.slackBuses,
    required this.pvBuses,
    required this.pqBuses,
  });
}