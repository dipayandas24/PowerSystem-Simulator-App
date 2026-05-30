import 'package:complex/complex.dart';

import 'models/bus.dart';
import 'models/branch.dart';

class YBusBuilder {
  final List<Bus> buses;
  final List<Branch> branches;

  YBusBuilder({
    required this.buses,
    required this.branches,
  });

  List<List<Complex>> build() {
    final n = buses.length;

    final yBus = List.generate(
      n,
      (_) => List.generate(
        n,
        (_) => Complex.zero,
      ),
    );

    for (final branch in branches) {
      final from = branch.fromBus;
      final to = branch.toBus;

      final z = Complex(
        branch.resistance,
        branch.reactance,
      );

      final y = Complex.one / z;

      final bShunt = Complex(
        0,
        branch.admittance / 2,
      );

      yBus[from][from] =
          yBus[from][from] + y + bShunt;

      yBus[to][to] =
          yBus[to][to] + y + bShunt;

      yBus[from][to] =
          yBus[from][to] - y;

      yBus[to][from] =
          yBus[to][from] - y;
    }

    return yBus;
  }

  void printYBus(List<List<Complex>> yBus) {
    for (int i = 0; i < yBus.length; i++) {
      final row = yBus[i]
          .map((c) =>
              '${c.real.toStringAsFixed(4)}'
              '${c.imaginary >= 0 ? '+' : ''}'
              '${c.imaginary.toStringAsFixed(4)}j')
          .join('   ');

      print(row);
    }
  }
}