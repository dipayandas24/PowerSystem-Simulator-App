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

    lines.add('=========================================');
    lines.add('Newton-Raphson Load Flow Results');
    lines.add('=========================================');
    lines.add('');
    lines.add('Total Components: $componentCount');
    lines.add('Total Connections: $connectionCount');
    lines.add('');
    lines.add('');
    lines.add('-----------------------------------------');
    lines.add('Extracting circuit data...');
    lines.add('-----------------------------------------');
    lines.add('');
    lines.add('  - Found ${buses.length} buses');
    lines.add('  - Found ${componentCount - buses.length} components');
    lines.add('');
    lines.add('');
    lines.add('-----------------------------------------');
    lines.add('Building Ybus matrix...');
    lines.add('-----------------------------------------');
    lines.add('');
    lines.add('  - Ybus matrix constructed');
    lines.add('  - Ybus Matrix (for debugging):');
    lines.add('');
    for (final row in yBus) {
      final rowString = row.map((c) {
        final real = c.real.toStringAsFixed(4);
        final imag = c.imaginary >= 0
            ? '+${c.imaginary.toStringAsFixed(4)}j'
            : '${c.imaginary.toStringAsFixed(4)}j';
        return '$real$imag';
      }).join('   ');
      lines.add('  [ $rowString ]');
    }
    lines.add('');
    lines.add('');
    lines.add('-----------------------------------------');
    lines.add('Initializing bus data...');
    lines.add('-----------------------------------------');
    lines.add('');
    lines.add('  - Slack buses: ${network.slackBuses}');
    lines.add('  - PV buses: ${network.pvBuses}');
    lines.add('  - PQ buses: ${network.pqBuses}');
    lines.add('');
    lines.add('');
    lines.add('-----------------------------------------');
    lines.add('Running Newton-Raphson Load Flow...');
    lines.add('-----------------------------------------');
    lines.add('');
    lines.add('Number of iterations: ${result.iterations}');
    lines.add('Converged: ${result.converged}');
    lines.add('');
    lines.add('=========================================');
    lines.add('');
    lines.add('Bus Voltages with Phase Angles:');
    lines.add('');
    for (int i = 0; i < result.voltage.length; i++) {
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

    lines.add('');
    lines.add('Bus Power Injections (Calculated):');
    lines.add('');

    for (int i = 0;
        i < result.pInjection.length;
        i++) {
      lines.add(
        '  Bus ${i + 1}: '
        'P = ${result.pInjection[i].toStringAsFixed(4)} p.u., Q = ${result.qInjection[i].toStringAsFixed(4)} p.u.',
      );
    }

    lines.add('');
    lines.add('=========================================');

    return lines;
  }
  
  static List<String> formatValidationFailure(
    List<String> messages,
  ) {
    final lines = <String>[];

    lines.add(
        '=========================================');
    lines.add('Load Flow Validation Failed');
    lines.add(
        '=========================================');
    lines.add('');

    for (final message in messages) {
      lines.add(message);
    }

    lines.add('');
    lines.add(
        '=========================================');

    return lines;
  }

  static List<String> formatLayoutLoaded({
    required String layoutName,
    required int totalComponents,
    required int totalConnections,
    required int generators,
    required int busBars,
    required int loads,
    required int transmissionLines,
    required int windGenerators,
    required int faults,
  }) {
    return [
      '=========================================',
      'Layout Loaded Successfully',
      '=========================================',
      '',
      'Layout Name: $layoutName',
      '',
      'Total Components: $totalComponents',
      'Total Connections: $totalConnections',
      '',
      'Generators: $generators',
      'BusBars: $busBars',
      'Loads: $loads',
      'Transmission Lines: $transmissionLines',
      'Wind Generators: $windGenerators',
      'Fault Components: $faults',
      '',
      'Canvas restored with loaded network data.',
      '',
      '=========================================',
    ];
  }

  static List<String> formatFaultAnalysisFailure(
    List<String> messages,
  ) {
    final lines = <String>[];

    lines.add('=========================================');
    lines.add('Fault Analysis Failed');
    lines.add('=========================================');
    lines.add('');

    for (final msg in messages) {
      lines.add(msg);
    }

    lines.add('');
    lines.add('=========================================');

    return lines;
  }

  static List<String> formatSimulationData({
    required List buses,
    required List branches,
    required dynamic network,
    required List<List<dynamic>> yBus,
  }) {
    final lines = <String>[];

    lines.add('=========================================');
    lines.add('Load Flow Raw Data');
    lines.add('=========================================');
    lines.add('');

    lines.add('Buses:');

    for (final bus in buses) {
      lines.add('');
      lines.add('${bus.name}(');
      lines.add('  V: ${bus.voltage}');
      lines.add('  θ: ${bus.angle}');
      lines.add('  P: ${bus.p}');
      lines.add('  Q: ${bus.q}');
      lines.add(')');
    }

    final busNameMap = {
      for (final bus in buses)
        bus.id: bus.name,
    };

    lines.add('');
    lines.add('Branches:');
    lines.add('');

    for (final branch in branches) {
      lines.add(
        'Between ${busNameMap[branch.fromBus]} '
        'and ${busNameMap[branch.toBus]}',
      );

      lines.add(
        '  R = ${branch.resistance} p.u.',
      );

      lines.add(
        '  X = ${branch.reactance} p.u.',
      );

      lines.add(
        '  B = ${branch.admittance} p.u.',
      );

      lines.add('');
    }

    lines.add('');

    lines.add(
      'Bus Count: ${network.busCount}',
    );
    lines.add(
      'Voltage: ${network.voltage}',
    );
    lines.add(
      'Theta: ${network.theta}',
    );
    lines.add(
      'Active Power: ${network.activePower}',
    );
    lines.add(
      'Reactive Power: ${network.reactivePower}',
    );
    lines.add(
      'Slack Buses: ${network.slackBuses}',
    );
    lines.add(
      'PV Buses: ${network.pvBuses}',
    );
    lines.add(
      'PQ Buses: ${network.pqBuses}',
    );

    lines.add('');
    lines.add('Ybus Matrix:');
    lines.add('');

    for (final row in yBus) {
      final formattedRow = row.map((c) {
        final real =
            c.real.toStringAsFixed(4);

        final imag =
            c.imaginary >= 0
                ? '+${c.imaginary.toStringAsFixed(4)}j'
                : '${c.imaginary.toStringAsFixed(4)}j';

        return '$real$imag';
      }).join('   ');

      lines.add('[ $formattedRow ]');
    }

    lines.add('');
    lines.add('=========================================');

    return lines;
  }
}