import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/power_component.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/ui_state_provider.dart';
import '../../providers/output_provider.dart';

import '../../../presentation/providers/contingency_provider.dart';
import '../../../simulation/contingency_analyzer.dart';
import '../../../simulation/contingency_formatter.dart';

class ParameterEditor extends ConsumerStatefulWidget {
  final PowerComponent component;
  final VoidCallback onClose;

  const ParameterEditor({
    Key? key,
    required this.component,
    required this.onClose,
  }) : super(key: key);

  @override
  ConsumerState<ParameterEditor> createState() => _ParameterEditorState();
}

class _ParameterEditorState extends ConsumerState<ParameterEditor> {
  late Map<String, TextEditingController> _controllers;
  late Map<String, dynamic> _parameters;

  @override
    void initState() {
    super.initState();

    _parameters = _getDefaultParameters(widget.component);

    // Load previously saved values
    widget.component.params.forEach((key, value) {
      if (_parameters.containsKey(key)) {
        if (_parameters[key] is bool) {
          _parameters[key] = value.toString().toLowerCase() == 'true';
        } else {
          _parameters[key] = value;
        }
      }
    });

    // print('LOADED PARAMS: ${widget.component.params}');
    // print('CURRENT PARAMETERS: $_parameters');

    _controllers = {};

    _parameters.forEach((key, value) {
      if (value is! bool &&
          value is! List &&
          key != 'Mode Selection') {
        _controllers[key] =
            TextEditingController(text: value.toString());
      }
    });

    // print(_controllers.keys);
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  Map<String, dynamic> _getDefaultParameters(PowerComponent component) {
    switch (component.type) {
      case 'Generator':
        return {
          'Voltage Magnitude (p.u.)': '1.0',
          'Slack Bus Generator': false,
          'Active Power (p.u.)': '1.0',
          'Phase Angle (degrees)': '0.0',
        };
      case 'BusBar':
        return {
          'Voltage (kV)': '33.0',
          'Current (A)': '1000',
        };
      case 'Transmission-Line':
        return {
          'Resistance R (p.u.)': '0.01',
          'Reactance X (p.u.)': '0.05',
          'Charging Admittance (p.u.)': '0.02',
        };
      case 'Load':
        return {
          'Active Power (p.u.)': '0.5',
          'Reactive Power (p.u.)': '0.2',
        };
      case 'Wind-Generator':
        return {
          'Active Power (p.u.)': '0.8',
          'Mode Selection': 'PQ Mode',
          'Voltage Magnitude (p.u.)': '1.0',
          'Reactive Power (p.u.)': '0.1',
        };
      case 'Fault':
        return {
          'Type': '3-Phase',
          'Duration (s)': '0.1',
          'Impedance (Ω)': '0.001',
        };
      default:
        return {};
    }
  }

  void _modifyValues() {
    final modifiedParams = <String, dynamic>{};

    _parameters.forEach((key, value) {
      if (_controllers.containsKey(key)) {
        modifiedParams[key] = _controllers[key]!.text;
      } else {
        modifiedParams[key] = value;
      }
    });
    
    print('SAVING: $modifiedParams');
    ref.read(appStateProvider.notifier).updateComponentParams(
      widget.component.id,
      modifiedParams,
    );

    ref.read(uiStateProvider.notifier).updateStatus(
      'Saved ${widget.component.displayName}',
    );

    widget.onClose();
  }

  void _deleteComponent() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Delete Component?',
          style: TextStyle(color: Colors.black),
        ),
        content: Text(
          'Delete ${widget.component.displayName}?',
          style: const TextStyle(color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final contingencyMode =
                  ref.read(contingencyModeProvider);

              if (contingencyMode) {
                final appState =
                    ref.read(appStateProvider);

                final result =
                    ContingencyAnalyzer.analyze(
                  outagedComponent:
                      widget.component,
                  components:
                      appState.components,
                  connections:
                      appState.connections,
                );

                final output =
                    ref.read(outputProvider.notifier);

                output.clear();

                output.addAll(
                  ContingencyFormatter.format(
                    result,
                  ),
                );

                if (!ref.read(uiStateProvider).outputPaneOpen) {
                  ref.read(uiStateProvider.notifier)
                      .toggleOutputPane();
                }
              }

              ref.read(appStateProvider.notifier)
                  .removeComponentById(
                widget.component.id,
              );

              ref.read(uiStateProvider.notifier)
                  .updateStatus(
                'Deleted ${widget.component.displayName}',
              );

              Navigator.pop(context);
              widget.onClose();
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 350, maxHeight: 550),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.darkGrey,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.component.type} #${widget.component.id}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.onClose,
                    child: const Icon(Icons.close, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),

            Flexible(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _buildParameterFields(),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: Tooltip(
                      message: 'Save',
                      child: Material(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          onTap: _modifyValues,
                          borderRadius: BorderRadius.circular(8),
                          child: const Icon(
                            Icons.save,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: Tooltip(
                      message: 'Delete',
                      child: Material(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          onTap: _deleteComponent,
                          borderRadius: BorderRadius.circular(8),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildParameterFields() {
    List<Widget> fields = [];

    _parameters.forEach((key, value) {
      if (value is bool) {
        fields.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  key,
                  style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
                ),
                Checkbox(
                  value: _parameters[key],
                  onChanged: (val) {
                    setState(() {
                      _parameters[key] = val ?? false;
                    });
                  },
                ),
              ],
            ),
          ),
        );
      } else if (key == 'Mode Selection') {
        fields.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  key,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                RadioListTile<String>(
                  dense: true,
                  title: const Text(
                    'PV Mode',
                    style: TextStyle(fontSize: 12, color: Colors.black),
                  ),
                  value: 'PV Mode',
                  groupValue: _parameters['Mode Selection'] as String?,
                  onChanged: (val) {
                    setState(() {
                      _parameters['Mode Selection'] = val ?? 'PV Mode';
                    });
                  },
                ),
                RadioListTile<String>(
                  dense: true,
                  title: const Text(
                    'PQ Mode',
                    style: TextStyle(fontSize: 12, color: Colors.black),
                  ),
                  value: 'PQ Mode',
                  groupValue: _parameters['Mode Selection'] as String?,
                  onChanged: (val) {
                    setState(() {
                      _parameters['Mode Selection'] = val ?? 'PQ Mode';
                    });
                  },
                ),
              ],
            ),
          ),
        );
      } else if (_controllers.containsKey(key)) {
        fields.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  key,
                  style: const TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _controllers[key],
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  style: const TextStyle(fontSize: 12, color: Colors.black),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        );
      }
    });

    return fields;
  }
}
