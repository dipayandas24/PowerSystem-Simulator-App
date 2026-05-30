import 'dart:math';

import 'package:complex/complex.dart';

import 'loadflow_result.dart';
import 'models/bus.dart';
import 'models/simulation_network.dart';

class ResultsFormatter {
  static List<String> formatLoadFlowResult({
    required LoadFlowResult result,
    required SimulationNetwork network,
    required List<Bus> buses,
    required List<List<Complex>> yBus,
    required int componentCount,
    required int connectionCount,
  }) {
    final lines = <String>[];

    lines.add(
        '=========================================');
    lines.add('');
    lines.add('Newton-Raphson Load Flow Results');
    lines.add('');
    lines.add(
        '=========================================');
    lines.add('');

    lines.add('Total Components: $componentCount');
    lines.add('Total Connections: $connectionCount');

    lines.add('');
    lines.add('');

    lines.add('Extracting circuit data...');
    lines.add('');

    lines.add('  - Found ${buses.length} buses');
    lines.add(
        '  - Found ${componentCount - buses.length} components');

    lines.add('');
    lines.add('Building Ybus matrix...');
    lines.add('');
    lines.add('  - Ybus matrix constructed');
    lines.add('  - Ybus Matrix (for debugging):');
    lines.add('');

    for (final row in yBus) {
      final rowString = row.map((c) {
        final real =
            c.real.toStringAsFixed(4);

        final imag =
            c.imaginary >= 0
                ? '+${c.imaginary.toStringAsFixed(4)}j'
                : '${c.imaginary.toStringAsFixed(4)}j';

        return '$real$imag';
      }).join('   ');

      lines.add('  [ $rowString ]');
    }

    lines.add('');
    lines.add('Initializing bus data...');
    lines.add('');

    lines.add(
        '  - Slack buses: ${network.slackBuses}');
    lines.add(
        '  - PV buses: ${network.pvBuses}');
    lines.add(
        '  - PQ buses: ${network.pqBuses}');

    lines.add('');
    lines.add('');
    lines.add(
        'Running Newton-Raphson Load Flow...');
    lines.add('');

    lines.add(
        '=========================================');
    lines.add('');

    lines.add(
        'Number of iterations: ${result.iterations}');
    lines.add('');

    lines.add(
        '=========================================');
    lines.add('');

    lines.add(
        'Bus Voltages with Phase Angles:');
    lines.add('');

    for (int i = 0;
        i < result.voltage.length;
        i++) {
      lines.add(
        '  Bus ${i + 1}: '
        '${result.voltage[i].toStringAsFixed(4)} p.u.  '
        '∠ ${(result.angle[i] * 180 / pi).toStringAsFixed(4)}°',
      );
    }

    lines.add('');
    lines.add('Bus Powers:');
    lines.add('');

    lines.add(
      '  Slack Bus Power (P, Q): '
      '${result.pSlack.toStringAsFixed(4)}, '
      '${result.qSlack.toStringAsFixed(4)} p.u.',
    );

    lines.add('');

    lines.add(
      '  Total Active Power Loss: '
      '${result.pLoss.toStringAsFixed(4)} p.u.',
    );

    lines.add(
      '  Total Reactive Power Loss: '
      '${result.qLoss.toStringAsFixed(4)} p.u.',
    );

    lines.add('');

    lines.add(
        '=========================================');

    return lines;
  }
}