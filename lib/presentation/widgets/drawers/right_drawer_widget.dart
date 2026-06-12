import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:complex/complex.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/constants.dart';
import '../../providers/ui_state_provider.dart';
import '../../../simulation/circuit_handler.dart';
import '../../../simulation/ybus_builder.dart';
import '../../../simulation/newton_raphson.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/output_provider.dart';
import '../../../simulation/results_formatter.dart';
import '../../../simulation/network_validator.dart';
import '../../../simulation/fault_analysis_service.dart';

class RightDrawerWidget extends ConsumerStatefulWidget {
  const RightDrawerWidget({Key? key}) : super(key: key);

  @override
  ConsumerState<RightDrawerWidget> createState() => _RightDrawerWidgetState();
}

class _RightDrawerWidgetState extends ConsumerState<RightDrawerWidget>
    with SingleTickerProviderStateMixin {
  late Map<String, bool> _expandedSections;
  late Map<String, String> _selectedValues;

  @override
  void initState() {
    super.initState();
    _expandedSections = {
      'loadFlow': true,
      'faultAnalysis': true,
      'contingency': true,
    };
    _selectedValues = {
      'loadFlowMethod': 'Newton-Raphson LF',
      'faultType': 'LLL Fault',
      'faultBus': 'Bus 1',
      'contingencyMode': 'Off',
    };
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(uiStateProvider);
    final drawerWidth = 250.0;
    final rightOffset = uiState.rightDrawerOpen ? 0.0 : drawerWidth;

    return AnimatedPositioned(
      right: -rightOffset,
      top: 0,
      duration: AppConstants.drawerAnimationDuration,
      child: Container(
        width: drawerWidth,
        height: MediaQuery.of(context).size.height,
        color: AppTheme.surfaceContainer,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.centerLeft,
              child: Text(
                'Analysis Tools',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.onSurfaceColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      // Load Flow Section
                      _AnalysisCard(
                        title: 'Load Flow',
                        icon: Icons.power_settings_new,
                        isExpanded: _expandedSections['loadFlow'] ?? true,
                        onExpandChanged: (value) {
                          setState(() {
                            _expandedSections['loadFlow'] = value;
                          });
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DropdownField(
                              label: 'Method',
                              value:
                                  _selectedValues['loadFlowMethod'] ??
                                  'Newton-Raphson LF',
                              items: AppConstants.loadFlowMethods,
                              onChanged: (value) {
                                setState(() {
                                  _selectedValues['loadFlowMethod'] =
                                      value ?? 'Newton-Raphson LF';
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            _ActionButton(
                              label: 'Run LF',
                              isSecondary: true,
                              onPressed: () {
                                final appState =
                                    ref.read(appStateProvider);

                                final method =
                                    _selectedValues['loadFlowMethod'];

                                if (method == 'Newton-Raphson LF') {
                                  try {
                                    final validation =
                                        NetworkValidator.validate(
                                      components: appState.components,
                                      connections: appState.connections,
                                    );

                                    if (!validation.isValid) {
                                      final output = ref.read(
                                          outputProvider.notifier);

                                      output.clear();
                                      output.addAll(
                                        ResultsFormatter
                                            .formatValidationFailure(
                                          validation.messages,
                                        ),
                                      );

                                      if (!ref
                                          .read(uiStateProvider)
                                          .outputPaneOpen) {
                                        ref
                                            .read(
                                                uiStateProvider.notifier)
                                            .toggleOutputPane();
                                      }

                                      return;
                                    }

                                    final circuit = CircuitHandler(
                                      components: appState.components,
                                      connections: appState.connections,
                                    );

                                    final buses =
                                        circuit.extractBuses();

                                    final branches =
                                        circuit.extractBranches();

                                    final network =
                                        circuit.getBusData();

                                    final yBus = YBusBuilder(
                                      buses: buses,
                                      branches: branches,
                                    ).build();

                                    final result =
                                        NewtonRaphson.solve(
                                      yBus: yBus,
                                      network: network,
                                    );

                                    final output = ref.read(
                                        outputProvider.notifier);

                                    final lines = ResultsFormatter
                                        .formatLoadFlowResult(
                                      result: result,
                                      network: network,
                                      buses: buses,
                                      yBus: yBus,
                                      componentCount:
                                          appState.components.length,
                                      connectionCount:
                                          appState.connections.length,
                                    );

                                    output.clear();
                                    output.addAll(lines);

                                    if (!ref
                                        .read(uiStateProvider)
                                        .outputPaneOpen) {
                                      ref
                                          .read(
                                              uiStateProvider.notifier)
                                          .toggleOutputPane();
                                    }

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Load Flow Completed',
                                        ),
                                      ),
                                    );
                                  } catch (e) {
                                    debugPrint(
                                      'Load Flow Error: $e',
                                    );

                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'LF Failed: $e',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Fault Analysis Section
                      _AnalysisCard(
                        title: 'Fault Analysis',
                        icon: Icons.flash_on,
                        isExpanded:
                            _expandedSections['faultAnalysis'] ?? true,
                        onExpandChanged: (value) {
                          setState(() {
                            _expandedSections['faultAnalysis'] = value;
                          });
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DropdownField(
                              label: 'Fault Bus',
                              value: _selectedValues['faultBus'] ??
                                  'Bus 1',
                              items: _getFaultBusOptions(
                                  ref.read(appStateProvider)),
                              onChanged: (value) {
                                setState(() {
                                  _selectedValues['faultBus'] =
                                      value ?? 'Bus 1';
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            _DropdownField(
                              label: 'Fault Type',
                              value:
                                  _selectedValues['faultType'] ??
                                  'LLL Fault',
                              items: const [
                                'LG Fault',
                                'LL Fault',
                                'LLG Fault',
                                'LLL Fault',
                                'LLLG Fault',
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedValues['faultType'] =
                                      value ?? 'LLL Fault';
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            _ActionButton(
                              label: 'Run Analysis',
                              isSecondary: true,
                              onPressed: () {
                                _runFaultAnalysis();
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Contingency Section
                      _AnalysisCard(
                        title: 'Contingency Mode',
                        icon: Icons.security,
                        isExpanded:
                            _expandedSections['contingency'] ?? true,
                        onExpandChanged: (value) {
                          setState(() {
                            _expandedSections['contingency'] = value;
                          });
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DropdownField(
                              label: 'Mode',
                              value:
                                  _selectedValues['contingencyMode'] ??
                                  'Off',
                              items: const ['Off', 'On'],
                              onChanged: (value) {
                                setState(() {
                                  _selectedValues['contingencyMode'] =
                                      value ?? 'Off';
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(6),
                                border: Border.all(
                                  color: AppTheme.tertiaryColor,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                _selectedValues['contingencyMode'] ==
                                        'On'
                                    ? 'Status: On\nRemoving components will trigger analysis'
                                    : 'Status: Off\nRemoving components will NOT trigger analysis',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: AppTheme.tertiaryColor,
                                      height: 1.4,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getFaultBusOptions(AppState appState) {
    final busBars = appState.components
        .where((c) => c.type == 'BusBar')
        .toList();
    return List.generate(
      busBars.length,
      (i) => 'Bus ${i + 1}',
    );
  }

  void _runFaultAnalysis() {
    try {
      final appState = ref.read(appStateProvider);

      // Validate network
      final validation = NetworkValidator.validate(
        components: appState.components,
        connections: appState.connections,
      );

      if (!validation.isValid) {
        final output = ref.read(outputProvider.notifier);
        output.clear();
        output.addAll(ResultsFormatter.formatValidationFailure(
          validation.messages,
        ));

        if (!ref.read(uiStateProvider).outputPaneOpen) {
          ref.read(uiStateProvider.notifier).toggleOutputPane();
        }
        return;
      }

      // Extract circuit data
      final circuit = CircuitHandler(
        components: appState.components,
        connections: appState.connections,
      );

      final buses = circuit.extractBuses();
      final branches = circuit.extractBranches();
      final network = circuit.getBusData();

      // Build Ybus
      final yBus = YBusBuilder(
        buses: buses,
        branches: branches,
      ).build();

      // Run LF first to get pre-fault voltages
      final lfResult = NewtonRaphson.solve(
        yBus: yBus,
        network: network,
      );

      if (!lfResult.converged) {
        final output = ref.read(outputProvider.notifier);
        output.clear();
        output.add(
            '❌ Load Flow did not converge. Cannot run fault analysis.');

        if (!ref.read(uiStateProvider).outputPaneOpen) {
          ref.read(uiStateProvider.notifier).toggleOutputPane();
        }
        return;
      }

      // Parse fault bus
      final faultBusStr = _selectedValues['faultBus'] ?? 'Bus 1';
      final faultBusNum =
          int.parse(faultBusStr.replaceAll('Bus ', '')) - 1;

      if (faultBusNum < 0 || faultBusNum >= buses.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid fault bus selected')),
        );
        return;
      }

      // Get fault impedance from fault component
      final faultComponent = appState.components.firstWhere(
        (c) => c.type == 'Fault',
        orElse: () => null as dynamic,
      );

      double faultImpedance = 0.0;
      if (faultComponent != null) {
        final impedanceStr =
            faultComponent.params['impedance'] ?? '0.0';
        faultImpedance = double.tryParse(impedanceStr) ?? 0.0;
      }

      // Get Zbus diagonal element for fault bus
      // For simplicity, we'll use inverse of Ybus diagonal
      final zBusElement = yBus[faultBusNum][faultBusNum];

      // Convert voltage magnitudes and angles to complex phasors
      final List<Complex> preFaultVoltages = List.generate(
        lfResult.voltage.length,
        (i) {
          final mag = lfResult.voltage[i];
          final angle = lfResult.angle[i] * (math.pi / 180);
          return Complex(
            mag * math.cos(angle),
            mag * math.sin(angle),
          );
        },
      );

      // Run fault analysis
      final faultAnalysisService = FaultAnalysisService(
        circuitHandler: circuit,
      );

      Map<String, dynamic> faultResult;
      final faultType = _selectedValues['faultType'] ?? 'LLL Fault';

      switch (faultType) {
        case 'LG Fault':
          faultResult = faultAnalysisService.analyzeLGFault(
            faultBusIndex: faultBusNum,
            preFaultVoltages: preFaultVoltages,
            Zbus: zBusElement,
            faultImpedance: faultImpedance,
          );
          break;
        case 'LL Fault':
          faultResult = faultAnalysisService.analyzeLLFault(
            faultBusIndex: faultBusNum,
            preFaultVoltages: preFaultVoltages,
            Zbus: zBusElement,
            faultImpedance: faultImpedance,
          );
          break;
        case 'LLG Fault':
          faultResult = faultAnalysisService.analyzeLLGFault(
            faultBusIndex: faultBusNum,
            preFaultVoltages: preFaultVoltages,
            Zbus: zBusElement,
            faultImpedance: faultImpedance,
          );
          break;
        case 'LLL Fault':
          faultResult = faultAnalysisService.analyzeLLLFault(
            faultBusIndex: faultBusNum,
            preFaultVoltages: preFaultVoltages,
            Zbus: zBusElement,
            faultImpedance: faultImpedance,
          );
          break;
        case 'LLLG Fault':
          faultResult = faultAnalysisService.analyzeLLLGFault(
            faultBusIndex: faultBusNum,
            preFaultVoltages: preFaultVoltages,
            Zbus: zBusElement,
            faultImpedance: faultImpedance,
          );
          break;
        default:
          faultResult = {'success': false, 'error': 'Unknown fault type'};
      }

      // Format and display results
      final output = ref.read(outputProvider.notifier);
      output.clear();
      output.addAll(
        faultAnalysisService.formatFaultResults(
          faultResult,
          componentCount: appState.components.length,
          connectionCount: appState.connections.length,
          busCount: buses.length,
          branchCount: branches.length,
        ),
      );

      if (!ref.read(uiStateProvider).outputPaneOpen) {
        ref.read(uiStateProvider.notifier).toggleOutputPane();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('$faultType Analysis Completed at $faultBusStr'),
        ),
      );
    } catch (e) {
      debugPrint('Fault Analysis Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fault Analysis Failed: $e')),
      );
    }
  }
}

class _AnalysisCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isExpanded;
  final ValueChanged<bool> onExpandChanged;
  final Widget child;

  const _AnalysisCard({
    required this.title,
    required this.icon,
    required this.isExpanded,
    required this.onExpandChanged,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.outlineVariant,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => onExpandChanged(!isExpanded),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      icon,
                      size: 16,
                      color: AppTheme.onSurfaceColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(
                            color: AppTheme.onSurfaceColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.expand_more,
                      size: 18,
                      color: AppTheme.outlineVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: isExpanded
                ? Container(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: AppTheme.outlineVariant,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: child,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppTheme.outlineVariant,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppTheme.outlineVariant,
              width: 1,
            ),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            dropdownColor: AppTheme.surfaceContainerHigh,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.onSurfaceColor,
                ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            items: items
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isSecondary;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.play_arrow, size: 16),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 10),
          backgroundColor: isSecondary
              ? AppTheme.secondaryColor
              : AppTheme.onSurfaceColor.withOpacity(0.1),
          foregroundColor: isSecondary ? Colors.white : AppTheme.onSurfaceColor,
        ),
      ),
    );
  }
}