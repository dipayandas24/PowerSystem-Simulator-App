import 'contingency_result.dart';
import 'dart:math';

class ContingencyFormatter {
    static List<String> format(
    ContingencyResult result,
  ) {
    final lines = <String>[];

    lines.add(
      '=========================================',
    );
    lines.add(
      'Contingency Analysis Results',
    );
    lines.add(
      '=========================================',
    );
    lines.add('');

    lines.add('Outaged Component:');
    lines.add(
      '  ${result.outagedComponent}',
    );
    lines.add('');

    lines.add(
      'Disconnected Components:',
    );

    if (result.disconnectedComponents.isEmpty) {
      lines.add('  None');
    } else {
      for (final component
          in result.disconnectedComponents) {
        lines.add(
          '  - $component',
        );
      }
    }

    lines.add('');

    if (result.errorMessage != null) {
      lines.add('Error:');
      lines.add(
        '  ${result.errorMessage}',
      );
      lines.add('');
    }

    lines.add(
      'Converged: ${result.converged}',
    );

    lines.add('');

    if (result.voltages.isNotEmpty) {
      lines.add(
        'Post-Contingency Bus Voltages:',
      );
      lines.add('');

      for (int i = 0;
          i < result.voltages.length;
          i++) {
        lines.add(
          '  Bus ${i + 1}: '
          '${result.voltages[i].toStringAsFixed(4)} p.u.  '
          '∠ ${(result.angles[i] * 180 / pi).toStringAsFixed(4)}°'
        );
      }

      lines.add('');
    }

    lines.add(
      'Voltage Violation Check:',
    );

    lines.add('');

    for (int i = 0;
        i < result.voltages.length;
        i++) {

      final v = result.voltages[i];

      String status;

      if (v < 0.95) {
        status = 'Under Voltage';
      } else if (v > 1.05) {
        status = 'Over Voltage';
      } else {
        status = 'Normal';
      }

      lines.add(
        '  Bus ${i + 1}: $status',
      );
    }

    lines.add('');

    lines.add(
      'Total Active Power Loss:',
    );
    lines.add(
      '  ${result.pLoss.toStringAsFixed(4)} p.u.',
    );

    lines.add('');

    lines.add(
      'Total Reactive Power Loss:',
    );
    lines.add(
      '  ${result.qLoss.toStringAsFixed(4)} p.u.',
    );

    lines.add('');

    lines.add(
      'Maximum Voltage Deviation:',
    );
    lines.add(
      '  ${result.maxVoltageDeviation.toStringAsFixed(4)} p.u.',
    );

    lines.add('');

    String severity;

    if (result.maxVoltageDeviation < 0.05) {
      severity = 'Low';
    }
    else if (result.maxVoltageDeviation < 0.10) {
      severity = 'Moderate';
    }
    else {
      severity = 'Severe';
    }

    lines.add(
      'Contingency Severity:',
    );

    lines.add(
      '  $severity',
    );

    lines.add('');

    lines.add(
      '=========================================',
    );

    return lines;
  }
}