import 'dart:math' as math;
import 'package:complex/complex.dart';
import 'models/bus.dart';
import 'models/branch.dart';
import 'circuit_handler.dart';
import '../domain/entities/power_component.dart';

class FaultAnalysisService {
  final CircuitHandler circuitHandler;

  FaultAnalysisService({required this.circuitHandler});

  /// Single Line to Ground (SLG) Fault - LG
  Map<String, dynamic> analyzeLGFault({
    required int faultBusIndex,
    required List<Complex> preFaultVoltages,
    required Complex Zbus,
    double faultImpedance = 0.0,
  }) {
    try {
      final Complex Z1 = Zbus;
      final Complex Z2 = Z1;
      final Complex Z0 = Complex(Z1.real * 2, Z1.imaginary * 2);
      final Complex Vf = preFaultVoltages[faultBusIndex];

      // Sequence current (3Vf / Z0 + Z1 + Z2 + 3*Zf)
      final Complex denominator =
          Z0 + Z1 + Z2 + Complex(faultImpedance * 3, 0);
      final Complex If = (Vf * Complex(3, 0)) / denominator;

      final Complex Ia = If;
      final Complex Ib = Complex(0, 0);
      final Complex Ic = Complex(0, 0);

      // Sequence components
      final Complex Ia0 = If / Complex(3, 0);
      final Complex Ia1 = If / Complex(3, 0);
      final Complex Ia2 = If / Complex(3, 0);

      final Complex Va1 = Vf - (Ia1 * Z1);
      final Complex Va2 = -(Ia2 * Z2);
      final Complex Va0 = -(Ia0 * Z0);

      // Phase voltages
      final Complex a = Complex(-0.5, 0.866); // operator a
      final Complex a2 = Complex(-0.5, -0.866); // operator a^2

      final Complex Va = Ia * Complex(faultImpedance, 0);
      final Complex Vb = Va0 + (a2 * Va1) + (a * Va2);
      final Complex Vc = Va0 + (a * Va1) + (a2 * Va2);

      return {
        'type': 'LG Fault',
        'fault_bus': faultBusIndex + 1,
        'Ia': Ia,
        'Ib': Ib,
        'Ic': Ic,
        'Va': Va,
        'Vb': Vb,
        'Vc': Vc,
        'Ia0': Ia0,
        'Ia1': Ia1,
        'Ia2': Ia2,
        'Va0': Va0,
        'Va1': Va1,
        'Va2': Va2,
        'Z0': Z0,
        'Z1': Z1,
        'Z2': Z2,
        'success': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'LG Fault analysis failed: $e',
      };
    }
  }

  /// Line to Line Fault - LL
  Map<String, dynamic> analyzeLLFault({
    required int faultBusIndex,
    required List<Complex> preFaultVoltages,
    required Complex Zbus,
    double faultImpedance = 0.0,
  }) {
    try {
      final Complex Z1 = Zbus;
      final Complex Z2 = Z1;
      final Complex Vf = preFaultVoltages[faultBusIndex];

      // Sequence current for LL fault
      final Complex denominator = Z1 + Z2 + Complex(faultImpedance * 2, 0);
      final Complex If = Vf / denominator;

      final Complex Ia = Complex(0, 0);
      final Complex Ib = If;
      final Complex Ic = -If;

      // Sequence components
      final Complex Ia1 = If / Complex(3, 0);
      final Complex Ia2 = -If / Complex(3, 0);

      final Complex Va1 = Vf - (Ia1 * Z1);
      final Complex Va2 = -(Ia2 * Z2);

      // Phase voltages
      final Complex a = Complex(-0.5, 0.866);
      final Complex a2 = Complex(-0.5, -0.866);

      final Complex Va = Va1 + Va2;
      final Complex Vb = (a2 * Va1) + (a * Va2);
      final Complex Vc = (a * Va1) + (a2 * Va2);

      return {
        'type': 'LL Fault',
        'fault_bus': faultBusIndex + 1,
        'Ia': Ia,
        'Ib': Ib,
        'Ic': Ic,
        'Va': Va,
        'Vb': Vb,
        'Vc': Vc,
        'Ia1': Ia1,
        'Ia2': Ia2,
        'Va1': Va1,
        'Va2': Va2,
        'Z1': Z1,
        'Z2': Z2,
        'success': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'LL Fault analysis failed: $e',
      };
    }
  }

  /// Line to Line to Ground Fault - LLG
  Map<String, dynamic> analyzeLLGFault({
    required int faultBusIndex,
    required List<Complex> preFaultVoltages,
    required Complex Zbus,
    double faultImpedance = 0.0,
  }) {
    try {
      final Complex Z0 = Complex(Zbus.real * 2, Zbus.imaginary * 2);
      final Complex Z1 = Zbus;
      final Complex Z2 = Z1;
      final Complex Vf = preFaultVoltages[faultBusIndex];

      // Sequence currents for LLG fault
      final Complex Z2Z0 = (Z2 * Z0) / (Z2 + Z0);
      final Complex denominator = Z1 + Z2Z0 + Complex(faultImpedance * 3, 0);

      final Complex Ia1 = Vf / denominator;
      final Complex Ia2 = -(Ia1 * Z0) / (Z2 + Z0);
      final Complex Ia0 = -(Ia1 + Ia2);

      // Phase currents
      final Complex a = Complex(-0.5, 0.866);
      final Complex a2 = Complex(-0.5, -0.866);

      final Complex Ia = Ia0 + Ia1 + Ia2;
      final Complex Ib = Ia0 + (a2 * Ia1) + (a * Ia2);
      final Complex Ic = Ia0 + (a * Ia1) + (a2 * Ia2);

      // Sequence voltages
      final Complex Va1 = Vf - (Ia1 * Z1);
      final Complex Va2 = -(Ia2 * Z2);
      final Complex Va0 = -(Ia0 * Z0);

      // Phase voltages
      final Complex Va = Va0 + Va1 + Va2;
      final Complex Vb = Va0 + (a2 * Va1) + (a * Va2);
      final Complex Vc = Va0 + (a * Va1) + (a2 * Va2);

      return {
        'type': 'LLG Fault',
        'fault_bus': faultBusIndex + 1,
        'Ia': Ia,
        'Ib': Ib,
        'Ic': Ic,
        'Va': Va,
        'Vb': Vb,
        'Vc': Vc,
        'Ia0': Ia0,
        'Ia1': Ia1,
        'Ia2': Ia2,
        'Va0': Va0,
        'Va1': Va1,
        'Va2': Va2,
        'Z0': Z0,
        'Z1': Z1,
        'Z2': Z2,
        'success': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'LLG Fault analysis failed: $e',
      };
    }
  }

  /// Three Phase Fault - LLL
  Map<String, dynamic> analyzeLLLFault({
    required int faultBusIndex,
    required List<Complex> preFaultVoltages,
    required Complex Zbus,
    double faultImpedance = 0.0,
  }) {
    try {
      final Complex Z1 = Zbus;
      final Complex Vf = preFaultVoltages[faultBusIndex];

      // For 3-phase fault, only Z1 is involved
      final Complex denominator = Z1 + Complex(faultImpedance, 0);
      final Complex If = Vf / denominator;

      // Only positive sequence current
      final Complex Ia = If;
      final Complex Ib = If * Complex(-0.5, -0.866);
      final Complex Ic = If * Complex(-0.5, 0.866);

      // Phase voltages
      final Complex Va = Vf - (If * Z1);
      final Complex Vb = Va * Complex(-0.5, -0.866);
      final Complex Vc = Va * Complex(-0.5, 0.866);

      return {
        'type': 'LLL Fault',
        'fault_bus': faultBusIndex + 1,
        'Ia': Ia,
        'Ib': Ib,
        'Ic': Ic,
        'Va': Va,
        'Vb': Vb,
        'Vc': Vc,
        'Z1': Z1,
        'success': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'LLL Fault analysis failed: $e',
      };
    }
  }

  /// Three Phase to Ground Fault - LLLG
  Map<String, dynamic> analyzeLLLGFault({
    required int faultBusIndex,
    required List<Complex> preFaultVoltages,
    required Complex Zbus,
    double faultImpedance = 0.0,
  }) {
    try {
      final Complex Z1 = Zbus;
      final Complex Vf = preFaultVoltages[faultBusIndex];

      // For LLLG fault
      final Complex denominator = Z1 + Complex(faultImpedance, 0);
      final Complex If = Vf / denominator;

      // Phase currents
      final Complex Ia = If;
      final Complex Ib = If * Complex(-0.5, -0.866);
      final Complex Ic = If * Complex(-0.5, 0.866);

      // Phase voltages
      final Complex Va = Complex(0, 0);
      final Complex Vb = Complex(0, 0);
      final Complex Vc = Complex(0, 0);

      return {
        'type': 'LLLG Fault',
        'fault_bus': faultBusIndex + 1,
        'Ia': Ia,
        'Ib': Ib,
        'Ic': Ic,
        'Va': Va,
        'Vb': Vb,
        'Vc': Vc,
        'Z1': Z1,
        'success': true,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'LLLG Fault analysis failed: $e',
      };
    }
  }

  /// Format fault results for display
  List<String> formatFaultResults(
    Map<String, dynamic> result, {
    required int componentCount,
    required int connectionCount,
    required int busCount,
    required int branchCount,
  }) {
    final lines = <String>[];

    lines.add('=========================================');
    lines.add('');
    lines.add('Fault Analysis Results');
    lines.add('');
    lines.add('=========================================');
    lines.add('');
    lines.add('Total Components: $componentCount');
    lines.add('Total Connections: $connectionCount');
    lines.add('Total Buses: $busCount');
    lines.add('Total Branches: $branchCount');
    lines.add('');

    if (!result['success']) {
      lines.add('Fault Analysis Failed');
      lines.add('');
      lines.add('Error: ${result['error']}');
      lines.add('');
      lines.add('=========================================');
      return lines;
    }

    lines.add('-----------------------------------------');
    lines.add('Fault Information');
    lines.add('-----------------------------------------');
    lines.add('');
    lines.add('Fault Type: ${result['type']}');
    lines.add('Fault Bus: Bus ${result['fault_bus']}');
    lines.add('');

    lines.add('-----------------------------------------');
    lines.add('Phase Currents (A)');
    lines.add('-----------------------------------------');
    lines.add('');

    final Complex Ia = result['Ia'] as Complex;
    final Complex Ib = result['Ib'] as Complex;
    final Complex Ic = result['Ic'] as Complex;

    lines.add('Ia: ${Ia.real.toStringAsFixed(4)} + j${Ia.imaginary.toStringAsFixed(4)}');
    lines.add('Ib: ${Ib.real.toStringAsFixed(4)} + j${Ib.imaginary.toStringAsFixed(4)}');
    lines.add('Ic: ${Ic.real.toStringAsFixed(4)} + j${Ic.imaginary.toStringAsFixed(4)}');
    lines.add('');
    lines.add('Ia Magnitude: ${Ia.abs().toStringAsFixed(4)} A');
    lines.add('Ib Magnitude: ${Ib.abs().toStringAsFixed(4)} A');
    lines.add('Ic Magnitude: ${Ic.abs().toStringAsFixed(4)} A');
    lines.add('');

    lines.add('-----------------------------------------');
    lines.add('Phase Voltages (V)');
    lines.add('-----------------------------------------');
    lines.add('');

    final Complex Va = result['Va'] as Complex;
    final Complex Vb = result['Vb'] as Complex;
    final Complex Vc = result['Vc'] as Complex;

    lines.add('Va: ${Va.real.toStringAsFixed(4)} + j${Va.imaginary.toStringAsFixed(4)}');
    lines.add('Vb: ${Vb.real.toStringAsFixed(4)} + j${Vb.imaginary.toStringAsFixed(4)}');
    lines.add('Vc: ${Vc.real.toStringAsFixed(4)} + j${Vc.imaginary.toStringAsFixed(4)}');
    lines.add('');
    lines.add('Va Magnitude: ${Va.abs().toStringAsFixed(4)} V');
    lines.add('Vb Magnitude: ${Vb.abs().toStringAsFixed(4)} V');
    lines.add('Vc Magnitude: ${Vc.abs().toStringAsFixed(4)} V');
    lines.add('');

    if (result.containsKey('Ia0')) {
      lines.add('-----------------------------------------');
      lines.add('Current Sequence Components (p.u.)');
      lines.add('-----------------------------------------');
      lines.add('');

      final Complex Ia0 = result['Ia0'] as Complex;
      final Complex Ia1 = result['Ia1'] as Complex;
      final Complex Ia2 = result['Ia2'] as Complex;

      lines.add('I₀: ${Ia0.abs().toStringAsFixed(4)} A');
      lines.add('I₁: ${Ia1.abs().toStringAsFixed(4)} A');
      lines.add('I₂: ${Ia2.abs().toStringAsFixed(4)} A');
      lines.add('');
    }

    if (result.containsKey('Va0')) {
      lines.add('-----------------------------------------');
      lines.add('Voltage Sequence Components (p.u.)');
      lines.add('-----------------------------------------');
      lines.add('');

      final Complex Va0 = result['Va0'] as Complex;
      final Complex Va1 = result['Va1'] as Complex;
      final Complex Va2 = result['Va2'] as Complex;

      lines.add('V₀: ${Va0.abs().toStringAsFixed(4)} V');
      lines.add('V₁: ${Va1.abs().toStringAsFixed(4)} V');
      lines.add('V₂: ${Va2.abs().toStringAsFixed(4)} V');
      lines.add('');
    }

    lines.add('=========================================');

    return lines;
  }
}