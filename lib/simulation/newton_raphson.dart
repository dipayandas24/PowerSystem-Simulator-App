import 'dart:math';

import 'package:complex/complex.dart';

import 'models/simulation_network.dart';
import 'loadflow_result.dart';
import 'matrix_utils.dart';

class NewtonRaphson {
  static const double tolerance = 1e-6;
  static const int maxIterations = 20;

  static LoadFlowResult solve({
    required List<List<Complex>> yBus,
    required SimulationNetwork network,
  }) {
    final nBus = network.busCount;

    final voltage = List<double>.from(
      network.voltage,
    );

    final theta = List<double>.from(
      network.theta,
    );

    bool converged = false;
    int iteration = 0;

    while (iteration < maxIterations) {
      iteration++;

      final mismatch = _calculateMismatch(
        yBus,
        voltage,
        theta,
        network,
      );

      double maxMismatch = 0;

      for (final value in mismatch) {
        maxMismatch = max(
          maxMismatch,
          value.abs(),
        );
      }

      // print(
      //   'ITER $iteration '
      //   'MAX MISMATCH = $maxMismatch',
      // );

      if (maxMismatch < tolerance) {
        converged = true;
        break;
      }

      final power = _calculatePower(
        yBus,
        voltage,
        theta,
      );

      final pCalc = power['P']!;
      final qCalc = power['Q']!;

      final jacobian = _buildJacobian(
        yBus,
        voltage,
        theta,
        pCalc,
        qCalc,
        network,
      );

      // print('===== ITER $iteration =====');
      // for (final row in jacobian) {
      //   print(row);
      // }

      final delta = MatrixUtils.solve(
        jacobian,
        mismatch,
      );

      // print('MISMATCH = $mismatch');
      // print('DELTA = $delta');

      final slack =
          network.slackBuses
              .map((e) => e - 1)
              .toList();

      final pq =
        network.pqBuses
            .map((e) => e - 1)
            .toList()
          ..sort();

      final nonSlack = <int>[];

      for (int i = 0; i < nBus; i++) {
        if (!slack.contains(i)) {
          nonSlack.add(i);
        }
      }

      int k = 0;

      // Update theta
      for (final bus in nonSlack) {
        theta[bus] += delta[k];
        k++;
      }

      // Update voltage
      for (final bus in pq) {
        voltage[bus] += delta[k];
        k++;
      }
    }

    final finalPower = _calculatePower(
      yBus,
      voltage,
      theta,
    );

    final pCalc = finalPower['P']!;
    final qCalc = finalPower['Q']!;

    double pSlack = 0.0;
    double qSlack = 0.0;

    if (network.slackBuses.isNotEmpty) {
      final slackBus =
          network.slackBuses.first - 1;

      pSlack = pCalc[slackBus];
      qSlack = qCalc[slackBus];
    }

    double pLoss = 0.0;
    double qLoss = 0.0;

    for (int i = 0; i < network.busCount; i++) {
      pLoss += pCalc[i];
      qLoss += qCalc[i];
    }

    return LoadFlowResult(
      voltage: voltage,
      angle: theta,
      iterations: iteration,
      converged: converged,
      pSlack: pSlack,
      qSlack: qSlack,
      pLoss: pLoss,
      qLoss: qLoss,
      pInjection: pCalc,
      qInjection: qCalc,
    );
  }

  static List<double> _calculateMismatch(
    List<List<Complex>> yBus,
    List<double> voltage,
    List<double> theta,
    SimulationNetwork network,
  ) {
    final pMismatch = <double>[];
    final qMismatch = <double>[];

    for (int i = 0; i < network.busCount; i++) {
      double pCalc = 0;
      double qCalc = 0;

      for (int j = 0; j < network.busCount; j++) {
        final g = yBus[i][j].real;
        final b = yBus[i][j].imaginary;

        final angle =
            theta[i] - theta[j];

        pCalc +=
            voltage[i] *
            voltage[j] *
            (g * cos(angle) +
                b * sin(angle));

        qCalc +=
            voltage[i] *
            voltage[j] *
            (g * sin(angle) -
                b * cos(angle));
      }

      final busNumber = i + 1;

      if (network.pqBuses.contains(busNumber) ||
          network.pvBuses.contains(busNumber)) {
        pMismatch.add(
          network.activePower[i] - pCalc,
        );
      }

      if (network.pqBuses.contains(busNumber)) {
        qMismatch.add(
          network.reactivePower[i] - qCalc,
        );
      }
    }

    return [
      ...pMismatch,
      ...qMismatch,
    ];
  }

  static Map<String, List<double>> _calculatePower(
    List<List<Complex>> yBus,
    List<double> voltage,
    List<double> theta,
  ) {
    final n = voltage.length;

    final pCalc =
        List<double>.filled(n, 0);

    final qCalc =
        List<double>.filled(n, 0);

    for (int i = 0; i < n; i++) {
      for (int j = 0; j < n; j++) {
        final g = yBus[i][j].real;
        final b = yBus[i][j].imaginary;

        final angle =
            theta[i] - theta[j];

        pCalc[i] +=
            voltage[i] *
            voltage[j] *
            (g * cos(angle) +
                b * sin(angle));

        qCalc[i] +=
            voltage[i] *
            voltage[j] *
            (g * sin(angle) -
                b * cos(angle));
      }
    }

    return {
      'P': pCalc,
      'Q': qCalc,
    };
  }

  static List<List<double>> _buildJacobian(
    List<List<Complex>> yBus,
    List<double> voltage,
    List<double> theta,
    List<double> pCalc,
    List<double> qCalc,
    SimulationNetwork network,
  ) {
    final slack =
        network.slackBuses
            .map((e) => e - 1)
            .toList();

    final pq =
      network.pqBuses
          .map((e) => e - 1)
          .toList()
        ..sort();

    final m = <int>[];

    for (int i = 0;
        i < network.busCount;
        i++) {
      if (!slack.contains(i)) {
        m.add(i);
      }
    }

    final j1 = List.generate(
      m.length,
      (_) => List<double>.filled(m.length, 0.0),
    );

    final j2 = List.generate(
      m.length,
      (_) => List<double>.filled(pq.length, 0.0),
    );

    final j3 = List.generate(
      pq.length,
      (_) => List<double>.filled(m.length, 0.0),
    );

    final j4 = List.generate(
      pq.length,
      (_) => List<double>.filled(pq.length, 0.0),
    );

    //
    // J1
    //
    for (int i = 0; i < m.length; i++) {
      for (int j = 0; j < m.length; j++) {
        final mi = m[i];
        final mj = m[j];

        if (mi == mj) {
          j1[i][j] =
              -qCalc[mi] -
              voltage[mi] *
                  voltage[mi] *
                  yBus[mi][mi]
                      .imaginary;
        } else {
          j1[i][j] =
              voltage[mi] *
              voltage[mj] *
              (yBus[mi][mj].real *
                      sin(theta[mi] -
                          theta[mj]) -
                  yBus[mi][mj]
                      .imaginary *
                      cos(theta[mi] -
                          theta[mj]));
        }
      }
    }

    //
    // J2
    //
    for (int i = 0; i < m.length; i++) {
      for (int j = 0; j < pq.length; j++) {
        final mi = m[i];
        final nj = pq[j];

        if (mi == nj) {
          j2[i][j] =
              (pCalc[mi] /
                      voltage[mi]) +
                  voltage[mi] *
                      yBus[mi][mi]
                          .real;
        } else {
          j2[i][j] =
              voltage[mi] *
              (yBus[mi][nj].real *
                      cos(theta[mi] -
                          theta[nj]) +
                  yBus[mi][nj]
                      .imaginary *
                      sin(theta[mi] -
                          theta[nj]));
        }
      }
    }

    //
    // J3
    //
    for (int i = 0; i < pq.length; i++) {
      for (int j = 0; j < m.length; j++) {
        final ni = pq[i];
        final mj = m[j];

        if (ni == mj) {
          j3[i][j] =
              pCalc[ni] -
              voltage[ni] *
                  voltage[ni] *
                  yBus[ni][ni]
                      .real;
        } else {
          j3[i][j] =
              -voltage[ni] *
              voltage[mj] *
              (yBus[ni][mj].real *
                      cos(theta[ni] -
                          theta[mj]) +
                  yBus[ni][mj]
                      .imaginary *
                      sin(theta[ni] -
                          theta[mj]));
        }
      }
    }

    //
    // J4
    //
    for (int i = 0; i < pq.length; i++) {
      for (int j = 0; j < pq.length; j++) {
        final ni = pq[i];
        final nj = pq[j];

        if (ni == nj) {
          j4[i][j] =
              (qCalc[ni] /
                      voltage[ni]) -
                  voltage[ni] *
                      yBus[ni][ni]
                          .imaginary;
        } else {
          j4[i][j] =
              voltage[ni] *
              (yBus[ni][nj].real *
                      sin(theta[ni] -
                          theta[nj]) -
                  yBus[ni][nj]
                      .imaginary *
                      cos(theta[ni] -
                          theta[nj]));
        }
      }
    }

    final jacobian =
        <List<double>>[];

    for (int i = 0; i < j1.length; i++) {
      jacobian.add([
        ...j1[i],
        ...j2[i],
      ]);
    }

    for (int i = 0; i < j3.length; i++) {
      jacobian.add([
        ...j3[i],
        ...j4[i],
      ]);
    }

    return jacobian;
  }
}